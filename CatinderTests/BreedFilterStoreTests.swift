import XCTest
@testable import Catinder

@MainActor
final class BreedFilterStoreTests: XCTestCase {
    private var fileURL: URL!

    override func setUp() {
        super.setUp()
        fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathComponent("breed-filter.txt")
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: fileURL.deletingLastPathComponent())
        super.tearDown()
    }

    func testDefaultFilterIsAll() {
        XCTAssertEqual(BreedFilterStore(fileURL: fileURL).selected, .all)
    }

    func testSelectedFilterSurvivesNewStoreInstance() {
        let store = BreedFilterStore(fileURL: fileURL)

        store.select(.siamese)

        XCTAssertEqual(BreedFilterStore(fileURL: fileURL).selected, .siamese)
    }

    func testResetRestoresAll() {
        let store = BreedFilterStore(fileURL: fileURL)
        store.select(.tabby)

        store.reset()

        XCTAssertEqual(BreedFilterStore(fileURL: fileURL).selected, .all)
    }

    func testBrokenFileFallsBackToAll() throws {
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try "dogs".write(to: fileURL, atomically: true, encoding: .utf8)

        XCTAssertEqual(BreedFilterStore(fileURL: fileURL).selected, .all)
    }

    func testFiltersMapToServiceBreedIDs() {
        XCTAssertNil(BreedFilter.all.breedID)
        XCTAssertEqual(BreedFilter.tabby.breedID, "tabby")
        XCTAssertEqual(BreedFilter.siamese.breedID, "siamese")
    }
}
