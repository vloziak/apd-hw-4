import XCTest
@testable import Catinder

@MainActor
final class FavoritesStoreTests: XCTestCase {
    private var fileURL: URL!

    private let milo = FixtureCatService.cats[0]
    private let luna = FixtureCatService.cats[1]
    private let leo = FixtureCatService.cats[2]

    override func setUp() {
        super.setUp()
        fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("favorites.json")
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: fileURL.deletingLastPathComponent())
        super.tearDown()
    }

    func testStartsEmpty() {
        XCTAssertTrue(FavoritesStore(fileURL: fileURL).cats.isEmpty)
    }

    func testAddKeepsInsertionOrder() {
        let store = FavoritesStore(fileURL: fileURL)
        store.add(leo)
        store.add(milo)
        store.add(luna)
        XCTAssertEqual(store.cats.map(\.id), ["leo", "milo", "luna"])
    }

    func testAddingSameCatTwiceIsIdempotent() {
        let store = FavoritesStore(fileURL: fileURL)
        store.add(milo)
        store.add(milo)
        XCTAssertEqual(store.cats.map(\.id), ["milo"])
    }

    func testRemoveThenAddAgainAppendsAtEnd() {
        let store = FavoritesStore(fileURL: fileURL)
        store.add(milo)
        store.add(luna)
        store.remove(id: "milo")
        store.add(milo)
        XCTAssertEqual(store.cats.map(\.id), ["luna", "milo"])
    }

    func testFavoritesSurviveNewStoreInstance() {
        let first = FavoritesStore(fileURL: fileURL)
        first.add(milo)
        first.add(luna)
        first.remove(id: "milo")

        let relaunched = FavoritesStore(fileURL: fileURL)
        XCTAssertEqual(relaunched.cats, [luna])
    }

    func testRemoveAllClearsDisk() {
        let store = FavoritesStore(fileURL: fileURL)
        store.add(milo)
        store.removeAll()
        XCTAssertTrue(FavoritesStore(fileURL: fileURL).cats.isEmpty)
    }

    func testAppConfigReadsScenarioAndReset() {
        let config = AppConfig(environment: ["CATINDER_SCENARIO": "fail-first", "CATINDER_RESET": "1"])
        XCTAssertEqual(config.scenario, "fail-first")
        XCTAssertTrue(config.shouldReset)

        let plain = AppConfig(environment: [:])
        XCTAssertNil(plain.scenario)
        XCTAssertFalse(plain.shouldReset)
    }

    func testFailFirstServiceFailsOnceThenReturnsMilo() async throws {
        let service = AppConfig(environment: ["CATINDER_SCENARIO": "fail-first"]).makeCatService()
        do {
            _ = try await service.nextCat(breedID: nil)
            XCTFail("First request should fail in fail-first scenario")
        } catch {}
        let cat = try await service.nextCat(breedID: nil)
        XCTAssertEqual(cat.id, "milo")
    }
}
