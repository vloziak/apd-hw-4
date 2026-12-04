import XCTest
import UIKit
@testable import Catinder

@MainActor
final class DiscoveryViewControllerTests: XCTestCase {
    private var fileURL: URL!
    private var filterURL: URL!

    override func setUp() {
        super.setUp()
        fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("favorites.json")
        filterURL = fileURL.deletingLastPathComponent().appendingPathComponent("breed-filter.txt")
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: fileURL.deletingLastPathComponent())
        super.tearDown()
    }

    private func view<T: UIView>(_ id: String, in root: UIView, as type: T.Type = T.self) -> T? {
        if root.accessibilityIdentifier == id, let match = root as? T { return match }
        for subview in root.subviews {
            if let match = view(id, in: subview, as: type) { return match }
        }
        return nil
    }

    private func wait(seconds: Double) async {
        try? await Task.sleep(for: .seconds(seconds))
    }

    func testRetryAfterFailureShowsMilo() async {
        let controller = DiscoveryViewController(
            service: FixtureCatService(failFirst: true),
            favoritesStore: FavoritesStore(fileURL: fileURL),
            breedFilterStore: BreedFilterStore(fileURL: filterURL)
        )
        controller.loadViewIfNeeded()
        await wait(seconds: 1.5)
        let retry = try! XCTUnwrap(view("cat.retry", in: controller.view, as: UIButton.self))
        let name = try! XCTUnwrap(view("cat.name", in: controller.view, as: UILabel.self))
        XCTAssertFalse(retry.isHidden, "Retry must be visible after a failure")
        XCTAssertTrue(name.isHidden)

        retry.sendActions(for: .touchUpInside)
        await wait(seconds: 1.5)

        XCTAssertFalse(name.isHidden)
        XCTAssertEqual(name.accessibilityValue, "milo")
        XCTAssertTrue(retry.isHidden)
    }

    func testFavoriteSavesDisplayedCatOnce() async {
        let store = FavoritesStore(fileURL: fileURL)
        let controller = DiscoveryViewController(
            service: FixtureCatService(),
            favoritesStore: store,
            breedFilterStore: BreedFilterStore(fileURL: filterURL)
        )
        controller.loadViewIfNeeded()
        await wait(seconds: 1.5)
        let favorite = try! XCTUnwrap(view("cat.favorite", in: controller.view, as: UIButton.self))

        favorite.sendActions(for: .touchUpInside)
        favorite.sendActions(for: .touchUpInside)

        XCTAssertEqual(store.cats.map(\.id), ["milo"])
    }

    func testSwitchingFilterWhileLoadingShowsCatOfNewFilter() async {
        let filterStore = BreedFilterStore(fileURL: filterURL)
        let controller = DiscoveryViewController(
            service: FixtureCatService(),
            favoritesStore: FavoritesStore(fileURL: fileURL),
            breedFilterStore: filterStore
        )
        controller.loadViewIfNeeded()
        let siamese = try! XCTUnwrap(view("breed.siamese", in: controller.view, as: UIButton.self))
        let name = try! XCTUnwrap(view("cat.name", in: controller.view, as: UILabel.self))
        let selection = try! XCTUnwrap(view("breed.selection", in: controller.view, as: UILabel.self))

        siamese.sendActions(for: .touchUpInside)

        XCTAssertEqual(selection.accessibilityValue, "siamese")
        await wait(seconds: 2.5)
        XCTAssertFalse(name.isHidden)
        XCTAssertEqual(name.accessibilityValue, "luna")
        XCTAssertEqual(filterStore.selected, .siamese)
    }
}
