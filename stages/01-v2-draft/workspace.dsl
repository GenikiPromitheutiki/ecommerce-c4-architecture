workspace "GenPro E-commerce - 01 v.2 Draft" "First target draft, transcribed from the Confluence page 'E-commerce v.2' (updated Dec 16). Bridge moves to AWS / Google Cloud and becomes the single hub for Magento, Skroutz and the ERP. Items marked TBD or OPEN are unresolved." {

    !identifiers hierarchical

    model {
        !include ../../common/model.dsl

        // --- Relationships (as drawn in the v.2 draft) ---
        employee -> client "Works in the ERP"
        client   -> erp "Reads and writes ERP data" "TBD: SoftOne client protocol"

        customer -> platform.magento "Browses and orders" "HTTPS"
        customer -> skroutz "Browses and orders" "HTTPS"

        // The admin now appears to work through the bridge, not directly in Magento / Skroutz.
        // OPEN: does the bridge get an admin UI, or does the admin still log in to Magento and Skroutz?
        admin -> platform.bridge "Administers integration and e-commerce data" "OPEN: admin UI?"

        // The bridge is the hub. Magento <-> Skroutz direct link is gone.
        platform.bridge -> erp "Syncs items, prices, stock, orders with the ERP" "TBD: API / DB"
        platform.bridge -> platform.magento "Pushes catalogue, stock, prices; pulls orders" "TBD"
        platform.bridge -> skroutz "Publishes feed, stock, prices; pulls orders" "TBD"

        // OPEN: the draft also shows a separate 'Local Db' attached to the SoftOne Cloud node, outside
        // the bridge. Not modelled until its role is clear (legacy replica? reporting copy?).

        // --- Deployment (as drawn) ---
        live = deploymentEnvironment "v.2 Draft" {
            deploymentNode "GenPro Central Store (on-prem)" "" "" {
                deploymentNode "Staff workstations" "" "Windows" {
                    // client app only; no containers of the platform remain on-prem
                }
            }
            deploymentNode "AWS / Google Cloud" "OPEN: provider not chosen yet" "" {
                deploymentNode "Bridge host" "" "TBD" {
                    containerInstance platform.bridge
                    containerInstance platform.bridgeDb
                }
            }
            deploymentNode "Papaki Infrastructure" "Hosting provider" "" {
                deploymentNode "Magento host" "" "TBD" {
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
        systemContext platform "Context" "v.2 draft system context" {
            include *
            autolayout lr
        }

        container platform "Containers" "v.2 draft containers" {
            include *
            autolayout lr
        }

        deployment platform live "Deployment" "v.2 draft deployment" {
            include *
            autolayout lr
        }

        !include ../../common/styles.dsl

        theme default
    }
}
