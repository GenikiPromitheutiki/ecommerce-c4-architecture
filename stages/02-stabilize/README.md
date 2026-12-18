# Stage 02: Stabilise (DRAFT)

Make the current integration observable and recoverable, without moving anything. Same hosting as stage 00. This is the cheapest stage and removes the risk that later stages inherit silent failures.

## What changes vs 00 As-Is

| Area | As-is | Stage 02 |
|---|---|---|
| Bridge to Magento | Direct two-way sync | Bridge publishes change commands to a durable queue; a worker applies them |
| Failures | TBD, assumed silent or manual | Retry with backoff, then dead-letter queue; nothing dropped silently |
| Duplicates | TBD | Idempotency key (entity id + version) recorded in the bridge DB |
| Drift detection | None known | Nightly read-only reconciliation ERP vs Magento vs Skroutz |
| Visibility | None known | Heartbeats, queue depth, last-success time, dead-letter count, alerts to admin |
| Magento <-> Skroutz | Direct | Unchanged (removed in stage 03) |
| Hosting | On-prem bridge, Papaki Magento | Unchanged |

## Explicitly out of scope
- Moving the bridge or any database to the cloud (stage 04).
- Removing the direct Magento <-> Skroutz link (stage 03).
- Replacing the bridge or changing the ERP integration method.
- High availability of the bridge host (it stays a single point of failure; documented in the deployment view).

## Suggested rollout (each step shippable and reversible)
1. **Observe only.** Add heartbeats, last-successful-sync time and log shipping. Change no behaviour. This also produces the data to verify the as-is model.
2. **Reconcile only.** Run the reconciliation job read-only and look at the drift report for two weeks. This sizes the real problem.
3. **Queue in shadow mode.** Bridge publishes to the queue, worker runs but only logs what it would apply. Compare with the existing direct sync.
4. **Cut over per entity.** Stock first (highest value, easy to validate), then prices, then orders. Keep the old path switchable for rollback.
5. **Enable alerting** on dead-letter count, queue age and missed heartbeat, with a named owner.

## Exit criteria (proposed, adjust to real data from steps 1 and 2)
- Every sync failure is either retried to success or visible in the dead-letter queue within minutes.
- Alert fires on: no successful sync for X minutes, dead-letter count above 0 for Y minutes, drift above Z items.
- Reprocessing the same command twice leaves Magento and the ERP unchanged.
- Stock and price drift between ERP and Magento is measured and trending down.
- Runbook exists for replaying the dead-letter queue.

## Risks
- The bridge's real mechanism is unknown (DB link, API, files). If it writes straight into Magento's database, the worker must either keep doing so or switch to the Magento API; this is the main design risk. See open questions in the top-level README.
- A broker on the bridge host adds one more thing to run on a single machine. A managed broker avoids that but adds an on-prem to cloud dependency before stage 04.
- Alert fatigue if thresholds are guessed. Start from step 1 and 2 data.

## Open decisions (see ADR-0002)
- Broker: self-hosted on the bridge host vs managed service.
- Monitoring: SaaS vs self-hosted.
- Worker technology: same stack as the bridge vs new.
