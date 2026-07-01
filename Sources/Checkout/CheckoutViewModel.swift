import Foundation

struct CheckoutViewModel {
    let cart: Cart
    let order: Order

    func subtotalText() -> String {
        return cart.cachedSubtotalLabel
    }
}
