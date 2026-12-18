# ADR-0002: Put a durable queue with retry and dead-letter handling between the bridge and its targets

- Status: proposed
- Date: 2026-12-18
- Stage affected: 02 stabilise

## Context
The bridge syncs the ERP with Magento directly, in both directions, and Magento talks directly to Skroutz. The diagrams show no retry, buffering or monitoring. We have not yet measured the failure modes; the working assumption is that a failed or partial sync is silent and is found by a person. Later stages (a central hub, cloud hosting) would only move this fragility, not remove it.

## Options considered
1. **Do nothing special, add logging only.** Cheapest. Failures become visible but are still not recovered automatically.
2. **Queue on the bridge host (e.g. RabbitMQ), worker with retry and DLQ.** Recoverable failures, replay, backpressure. One more component on a single host.
3. **Managed queue in a cloud provider.** No broker to operate. Introduces an on-prem to cloud dependency and a provider choice before stage 04.
4. **Database-backed outbox table in the bridge DB, polled by the worker.** No new infrastructure, transactional with the bridge's own state, easy to replay. Lower throughput, hand-built retry logic.

## Decision
Proposed: option 2 or 4, chosen after the observe-only and reconcile-only steps show volumes and failure patterns. The model draws a generic "Sync Queue" and "Dead-Letter Queue"; the technology stays TBD. Option 4 is the likely fit if volumes are small and the bridge DB is reliable.

## Consequences
- Every command carries an idempotency key; workers must be safe to run twice.
- Operating a broker (option 2) or an outbox (option 4) becomes part of the runbook.
- Failures turn into dead-letter items that someone must own and triage.
- Gives stage 03 (integration layer) a ready pattern: the queue becomes the seam where an event broker or iPaaS can replace the bridge.
- Rollback: keep the old direct path switchable per entity during cut-over.
