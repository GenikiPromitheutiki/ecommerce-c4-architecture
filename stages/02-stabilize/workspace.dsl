workspace "GenPro E-commerce - 02 Stabilise" "DRAFT. Same topology and hosting as 00 As-Is. Adds a durable queue, idempotent workers, dead-letter handling, reconciliation and monitoring so that sync failures become visible and recoverable. No cloud migration and no change to Magento or the ERP. Items marked TBD or OPEN are decisions still to be made." {

    !identifiers hierarchical

    model {
        !include ../../common/model.dsl

        // --- New in this stage ---
        ops = softwareSystem "Monitoring & Alerting" "Collects logs, metrics and heartbeats; alerts the admin when sync is late, failing or drifting. OPEN: SaaS or self-hosted." "External,Ops"

        !element platform {
            syncQueue = container "Sync Queue" "Durable queue of change commands (stock, price, product, order). Decouples detecting a change from applying it." "Message broker (TBD: RabbitMQ / managed)" "Queue"
            deadLetter = container "Dead-Letter Queue" "Holds commands that still fail after the retry budget. Never dropped silently; replayable." "Message broker" "Queue"
            worker = container "Sync Worker" "Applies commands to Magento and the ERP idempotently, with retry and exponential backoff. Records processed keys." "TBD (same stack as bridge)" "Integration"
            reconciler = container "Reconciliation Job" "Scheduled, read-only comparison of ERP vs Magento vs Skroutz (stock, price, order status). Reports drift; does not fix it." "Scheduled job" "Integration"
        }

        // --- People and external systems (unchanged from as-is) ---
        employee -> client "Works in the ERP"
        admin    -> client "Maintains ERP data"
        client   -> erp "Reads and writes ERP data" "TBD: SoftOne client protocol"

        customer -> platform.magento "Browses and orders" "HTTPS"
        customer -> skroutz "Browses and orders" "HTTPS"

        admin -> platform.magento "Administers shop"
        admin -> skroutz "Manages listings and orders" "Skroutz merchant portal"

        // Magento <-> Skroutz stays direct in this stage; removing it is stage 03.
        platform.magento -> skroutz "Publishes product feed, stock and prices" "TBD: XML feed / API"
        skroutz -> platform.magento "Sends marketplace orders" "TBD: API / polling"

        // --- Changed: the bridge detects changes and publishes; the worker applies them ---
        platform.bridge -> erp "Detects changes in items, prices, stock, orders" "TBD: DB link / API / files"
        platform.bridge -> platform.syncQueue "Publishes change commands with an idempotency key (entity id + version)"
        platform.bridge -> platform.bridgeDb "Reads and writes sync state"

        platform.worker -> platform.syncQueue "Consumes; acknowledges only after success; retries with backoff"
        platform.worker -> platform.deadLetter "Parks a command after N failed attempts"
        platform.worker -> platform.magento "Applies catalogue, stock and price updates; fetches orders" "TBD: Magento API"
        platform.worker -> erp "Writes orders back to the ERP" "TBD"
        platform.worker -> platform.bridgeDb "Records processed idempotency keys"

        // --- Reconciliation ---
        platform.reconciler -> erp "Reads stock, prices, order status" "read-only"
        platform.reconciler -> platform.magento "Reads stock, prices, order status" "read-only"
        platform.reconciler -> skroutz "Reads listed stock / prices" "read-only; TBD: feed or API"
        platform.reconciler -> ops "Sends drift report"

        // --- Observability ---
        platform.bridge -> ops "Heartbeat, last successful sync time, error logs"
        platform.worker -> ops "Throughput, retry count, error logs"
        platform.syncQueue -> ops "Queue depth, oldest message age"
        platform.deadLetter -> ops "Dead-letter count"
        platform.magento -> ops "Health check, error logs" "TBD: agent / log shipping"
        ops -> admin "Alerts" "Email / chat (OPEN)"

        // --- Deployment ---
        live = deploymentEnvironment "Stabilise" {
            deploymentNode "GenPro Central Store (on-prem)" "" "Physical / VM" {
                deploymentNode "Bridge host" "" "TBD: OS" {
                    containerInstance platform.bridge
                    containerInstance platform.worker
                    containerInstance platform.reconciler
                    containerInstance platform.bridgeDb
                    containerInstance platform.syncQueue
                    containerInstance platform.deadLetter
                }
            }
            deploymentNode "Papaki Infrastructure" "Hosting provider" "" {
                deploymentNode "Magento host" "" "TBD" {
                    containerInstance platform.magento
                }
            }
            deploymentNode "Monitoring" "OPEN: SaaS or self-hosted" "" {
                softwareSystemInstance ops
            }
            deploymentNode "SoftOne Cloud" "Vendor-hosted" "" {
                softwareSystemInstance erp
            }
            deploymentNode "Skroutz" "Vendor-hosted" "" {
                softwareSystemInstance skroutz
            }
        }
    }

    views {
        systemContext platform "Context" "Stage 02 system context" {
            include *
            autolayout lr
        }

        container platform "Containers" "Stage 02 containers" {
            include *
            autolayout lr
        }

        deployment platform live "Deployment" "Stage 02 deployment. Note: everything on the bridge host is still a single point of failure; fixed in stage 04." {
            include *
            autolayout lr
        }

        dynamic platform "StockChangeWithFailure" "A stock change in the ERP reaches Magento while Magento is failing. Shows retry, dead-letter and alert." {
            platform.bridge -> erp "1. Detects stock change"
            platform.bridge -> platform.syncQueue "2. Publishes stock-update (key = sku + version)"
            platform.worker -> platform.syncQueue "3. Consumes the command"
            platform.worker -> platform.magento "4. Applies update (Magento times out)"
            platform.worker -> platform.syncQueue "5. Retries with backoff (not acknowledged)"
            platform.worker -> platform.deadLetter "6. Parks the command after N failures"
            platform.deadLetter -> ops "7. Dead-letter count rises"
            ops -> admin "8. Alerts the admin"
            autolayout lr
        }

        !include ../../common/styles.dsl

        theme default
    }
}
