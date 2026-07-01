import Foundation

enum FulfillmentType {
    case standard
    case subscription
    case sameDayDelivery
    case freight
}

struct LineItem {
    let sku: String
    var priceCents: Int
    var quantity: Int
}

struct Order {
    let id: String
    let fulfillment: FulfillmentType
}

struct Cart {
    var items: [LineItem]
    var subtotalCents: Int
    var cachedSubtotalLabel: String

    static func make(items: [LineItem]) -> Cart {
        let subtotal = items.reduce(0) { $0 + $1.priceCents * $1.quantity }
        return Cart(
            items: items,
            subtotalCents: subtotal,
            cachedSubtotalLabel: CurrencyFormatter.string(fromCents: subtotal)
        )
    }

    mutating func applyPriceOverride(sku: String, newPriceCents: Int) {
        for i in items.indices where items[i].sku == sku {
            items[i].priceCents = newPriceCents
        }
        subtotalCents = items.reduce(0) { $0 + $1.priceCents * $1.quantity }
    }
}

enum CurrencyFormatter {
    static func string(fromCents cents: Int) -> String {
        return String(format: "$%.2f", Double(cents) / 100.0)
    }
}
