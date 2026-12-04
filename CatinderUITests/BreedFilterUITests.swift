import XCTest

final class BreedFilterUITests: XCTestCase {

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    private func selection(in app: XCUIApplication) -> String? {
        element("breed.selection", in: app).value as? String
    }

    func testControlsSelectFiltersAndExposeSelection() {
        let app = launchApp(scenario: "success", reset: true)
        waitForCat("milo", in: app)
        XCTAssertEqual(selection(in: app), "all")

        app.buttons["breed.tabby"].tap()
        XCTAssertEqual(selection(in: app), "tabby")
        waitForCat("milo", in: app)

        app.buttons["breed.siamese"].tap()
        XCTAssertEqual(selection(in: app), "siamese")
        waitForCat("luna", in: app)

        app.buttons["breed.all"].tap()
        XCTAssertEqual(selection(in: app), "all")
        waitForCat("luna", in: app)
    }

    func testTabbyCyclesMiloLeoMilo() {
        let app = launchApp(scenario: "success", reset: true)
        waitForCat("milo", in: app)

        app.buttons["breed.tabby"].tap()
        waitForCat("milo", in: app)
        app.buttons["cat.next"].tap()
        waitForCat("leo", in: app)
        app.buttons["cat.next"].tap()
        waitForCat("milo", in: app)
    }

    func testSiameseCyclesLuna() {
        let app = launchApp(scenario: "success", reset: true)
        waitForCat("milo", in: app)

        app.buttons["breed.siamese"].tap()
        waitForCat("luna", in: app)
        app.buttons["cat.next"].tap()
        waitForCat("luna", in: app)
    }

    func testFilterSurvivesRelaunchAndResetRestoresAll() {
        let app = launchApp(scenario: "success", reset: true)
        waitForCat("milo", in: app)
        app.buttons["breed.siamese"].tap()
        waitForCat("luna", in: app)

        relaunch(app)
        waitForCat("luna", in: app)
        XCTAssertEqual(selection(in: app), "siamese")

        app.terminate()
        launchApp(app, scenario: "success", reset: true)
        waitForCat("milo", in: app)
        XCTAssertEqual(selection(in: app), "all")
    }

    func testSwitchingFiltersKeepsFavoritesAndFilteredCatCanBeSavedAndRemoved() {
        let app = launchApp(scenario: "success", reset: true)
        waitForCat("milo", in: app)
        app.buttons["cat.favorite"].tap()

        app.buttons["breed.tabby"].tap()
        waitForCat("milo", in: app)
        app.buttons["breed.siamese"].tap()
        waitForCat("luna", in: app)
        app.buttons["cat.favorite"].tap()
        app.buttons["nav.favorites"].tap()

        XCTAssertTrue(element("favorite.luna", in: app).waitForExistence(timeout: 5))
        XCTAssertEqual(favoriteIDsTopToBottom(in: app), ["milo", "luna"])

        app.buttons["favorite.remove.luna"].tap()
        waitForDisappearance(element("favorite.luna", in: app))
        XCTAssertEqual(favoriteIDsTopToBottom(in: app), ["milo"])
    }
}
