import Foundation

struct Product {
    init(json: [String: Any]) {}
}

struct ProductsCarousels {
    var total: Int = 0
    var products: [Product] = []
    var relatedSearches: [String] = []
    init(json: [String: Any]) {
        self.total = (json["total"] as? Int) ?? 0
    }
}

struct PLPBuyItAgainDisplayCase {
    let seeAllButtonTitle: String
    let productCarousel: ProductsCarousels
}
