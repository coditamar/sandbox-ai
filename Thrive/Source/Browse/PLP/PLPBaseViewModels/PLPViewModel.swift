import Foundation
import Combine

enum PLPType {
    case browse
    case search
}

enum OptimizelyFeature: String {
    case discoveryRelatedSearchUI
}

protocol FeatureFlags {
    func isEnabled(_ feature: OptimizelyFeature) -> Bool
}

final class PLPViewModel {

    enum Sections: Int {
        case buyItAgain
        case membersSearches
        case sortAndFilter
        case products
        case relatedSearches
    }

    let type: PLPType
    let flags: FeatureFlags

    var sectionIndexMap: [Int] = []
    var buyItAgainViewModel: [PLPBuyItAgainDisplayCase] = []
    var productsResponse: ProductsCarousels?

    var isTypeSearch: Bool { type == .search }

    init(type: PLPType, flags: FeatureFlags) {
        self.type = type
        self.flags = flags
    }

    private var hasBuyItAgain: Bool {
        !buyItAgainViewModel.isEmpty
    }

    // Related-search UI is gated behind the discoveryRelatedSearchUI experiment.
    private var showsRelatedSearchUI: Bool {
        isTypeSearch && flags.isEnabled(.discoveryRelatedSearchUI)
    }

    func updateSectionIndexMap() {
        var newMap: [Int] = defaultSectionOrder()

        guard let buyItAgainIndex = newMap.firstIndex(of: Sections.buyItAgain.rawValue) else {
            sectionIndexMap = newMap
            return
        }

        var targetIndex: Int?

        if let sortFilterIndex = newMap.firstIndex(of: Sections.sortAndFilter.rawValue) {
            targetIndex = sortFilterIndex
        }

        if let target = targetIndex, target != buyItAgainIndex {
            let section = newMap.remove(at: buyItAgainIndex)
            newMap.insert(section, at: target)
        }

        sectionIndexMap = newMap
    }

    private func defaultSectionOrder() -> [Int] {
        if showsRelatedSearchUI {
            return [
                Sections.products.rawValue,
                Sections.membersSearches.rawValue,
                Sections.relatedSearches.rawValue,
                Sections.sortAndFilter.rawValue,
                Sections.buyItAgain.rawValue,
            ]
        }
        return [
            Sections.products.rawValue,
            Sections.sortAndFilter.rawValue,
            Sections.buyItAgain.rawValue,
        ]
    }
}
