workspace "GenPro E-commerce - 00 As-Is" "Current state, transcribed from the Confluence draw.io page 'E-commerce Infrastructure' (updated Dec 16). Items marked TBD are not visible in the diagram and must be verified." {

    !identifiers hierarchical

    model {
        !include ../../common/model.dsl

        // --- Relationships (as drawn in the as-is diagram) ---
        employee -> client "Works in the ERP"
        admin    -> client "Maintains ERP data"
        client   -> erp "Reads and writes ERP data" "TBD: SoftOne client protocol"

        customer -> platform.magento "Browses and orders" "HTTPS"
        customer -> skroutz "Browses and orders" "HTTPS"

        admin -> platform.magento "Administers shop"
        admin -> skroutz "Manages listings and orders" "Skroutz merchant portal"

        // The bridge talks directly to the ERP cloud database (see diagram).
        platform.bridge -> erp "Syncs items, prices, stock, orders directly with the ERP cloud database" "TBD: DB link / API / files"
        platform.bridge -> platform.magento "Pushes catalogue, stock, prices; pulls orders" "TBD: Magento API or DB"

        // Magento <-> Skroutz is a direct two-way link today (see diagram).
        platform.magento -> skroutz "Publishes product feed, stock and prices" "TBD: XML feed / API"
        skroutz -> platform.magento "Sends marketplace orders" "TBD: API / polling"

        // --- Deployment (as drawn) ---
        live = deploymentEnvironment "As-Is" {
            deploymentNode "GenPro Central Store (on-prem)" "" "Physical / VM" {
                deploymentNode "Bridge host" "" "TBD: OS" {
                    containerInstance platform.bridge
                    containerInstance platform.bridgeDb
                }
            }
            deploymentNode "Papaki Infrastructure" "Hosting provider" "" {
                deploymentNode "Magento host" "" "TBD: shared / VPS / dedicated" {
                    containerInstance platform.magento
                }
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
        systemContext platform "Context" "As-is system context" {
            include *
            autolayout lr
        }

        container platform "Containers" "As-is containers" {
            include *
            autolayout lr
        }

        deployment platform live "Deployment" "As-is deployment" {
            include *
            autolayout lr
        }

        !include ../../common/styles.dsl

        theme default
    }
}
