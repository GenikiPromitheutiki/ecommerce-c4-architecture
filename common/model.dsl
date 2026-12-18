// Shared elements. Included INSIDE the `model { }` block of every stage workspace.
// Only elements live here; relationships and deployment differ per stage.

customer = person "Customer" "Buys through the Magento storefront or through the Skroutz marketplace."
employee = person "GenPro Employee" "Back-office user working in the ERP."
admin    = person "GenPro E-commerce Admin" "Manages catalogue, orders and marketplace listings."

erp = softwareSystem "SoftOne ERP (Cloud)" "System of record for items, prices, stock, customers and orders. Hosted by SoftOne, with its own cloud database." "External,ERP"

client = softwareSystem "SoftOne GenPro Client App" "Desktop client used by GenPro staff to work in the ERP." "Desktop"

skroutz = softwareSystem "Skroutz Marketplace" "Third-party marketplace (skroutz.gr). Lists GenPro products and sends orders." "External,Marketplace"

platform = softwareSystem "GenPro E-commerce Platform" "Online sales stack: storefront, marketplace integration and ERP synchronisation." {
    magento = container "Magento E-commerce" "Storefront, catalogue and order management. Also manages the Skroutz marketplace integration." "Magento" "Storefront"
    bridge = container "GenPro Bridge" "Synchronisation service between the ERP and the e-commerce side. TBD: technology, schedule, direction per entity." "TBD" "Integration"
    bridgeDb = container "Bridge Local DB" "Staging / mapping store used by the bridge. TBD: engine and contents." "TBD" "Database"
}

platform.bridge -> platform.bridgeDb "Reads and writes"
