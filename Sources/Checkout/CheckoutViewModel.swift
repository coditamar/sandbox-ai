import Foundation

struct CheckoutViewModel {
    let cart: Cart
    let order: Order

    static let freeShippingThresholdCents = 3500

    // Auto-reorder is a subscription-only perk (per the growth spec).
    func shouldEnableAutoReorder() -> Bool {
        return order.fulfillment != .standard
    }

    func isFreeShippingEligible() -> Bool {
        return cart.subtotalCents >= Self.freeShippingThresholdCents
    }

    func subtotalText() -> String {
        return cart.cachedSubtotalLabel
    }

    func freeShippingBadgeText() -> String {
        if isFreeShippingEligible() {
            return "Free shipping unlocked! Subtotal \(cart.cachedSubtotalLabel)"
        }
        return "Spend a little more to unlock free shipping. Subtotal \(cart.cachedSubtotalLabel)"
    }
}
