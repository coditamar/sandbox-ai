import XCTest

final class FakeFeatureFlags: FeatureFlags {
    var enabled: Set<OptimizelyFeature> = []
    func isEnabled(_ feature: OptimizelyFeature) -> Bool { enabled.contains(feature) }
}

final class PLPViewModelTests: XCTestCase {

    private func searchVMWithBuyItAgain(relatedSearches: [String]) -> PLPViewModel {
        let flags = FakeFeatureFlags()
        // The Buy It Again search ordering ships behind the discoveryRelatedSearchUI experiment.
        flags.enabled.insert(.discoveryRelatedSearchUI)

        let subject = PLPViewModel(type: .search, flags: flags)

        var response = ProductsCarousels(json: ["total": 100])
        response.relatedSearches = relatedSearches
        response.products = [Product(json: [:])]
        subject.productsResponse = response

        subject.buyItAgainViewModel = [PLPBuyItAgainDisplayCase(
            seeAllButtonTitle: "See All",
            productCarousel: response
        )]
        return subject
    }

    func testUpdateSectionIndexMap_search_buyItAgain_aboveMembersSearchAndSortFilter() {
        let subject = searchVMWithBuyItAgain(relatedSearches: ["almond milk"])

        subject.updateSectionIndexMap()

        let map = subject.sectionIndexMap
        guard let biaIndex = map.firstIndex(of: PLPViewModel.Sections.buyItAgain.rawValue),
              let membersIndex = map.firstIndex(of: PLPViewModel.Sections.membersSearches.rawValue),
              let sortFilterIndex = map.firstIndex(of: PLPViewModel.Sections.sortAndFilter.rawValue) else {
            return XCTFail("Expected buyItAgain, membersSearches and sortAndFilter in the map: \(map)")
        }

        XCTAssertLessThan(biaIndex, membersIndex, "Buy It Again should render above Members also searched for")
        XCTAssertLessThan(membersIndex, sortFilterIndex, "Members also searched for should render above Sort & Filter")
    }

    func testUpdateSectionIndexMap_search_buyItAgain_aboveSortFilter_whenNoMembersSearch() {
        let subject = searchVMWithBuyItAgain(relatedSearches: [])

        subject.updateSectionIndexMap()

        let map = subject.sectionIndexMap
        guard let biaIndex = map.firstIndex(of: PLPViewModel.Sections.buyItAgain.rawValue),
              let sortFilterIndex = map.firstIndex(of: PLPViewModel.Sections.sortAndFilter.rawValue) else {
            return XCTFail("Expected buyItAgain and sortAndFilter in the map: \(map)")
        }

        XCTAssertLessThan(biaIndex, sortFilterIndex, "Buy It Again should render above Sort & Filter on search")
    }
}
