import XCTest

final class FavoritesUITests: XCTestCase {

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    func testNavigationControlsExistAndDiscoveryIsSelected() {
        let app = launchApp(scenario: "success", reset: true)

        let discoveryTab = app.buttons["nav.discovery"]
        let favoritesTab = app.buttons["nav.favorites"]
        XCTAssertTrue(discoveryTab.waitForExistence(timeout: 5))
        XCTAssertTrue(discoveryTab.isHittable)
        XCTAssertTrue(favoritesTab.isHittable)
        XCTAssertTrue(discoveryTab.isSelected)
        XCTAssertFalse(favoritesTab.isSelected)
    }

    func testNavigationWorksWhileRequestIsPending() {
        let app = launchApp(scenario: "loading", reset: true)
        XCTAssertTrue(app.activityIndicators["cat.loading"].waitForExistence(timeout: 5))

        XCTAssertTrue(app.buttons["nav.favorites"].isHittable)
        app.buttons["nav.favorites"].tap()
        XCTAssertTrue(element("favorites.empty", in: app).waitForExistence(timeout: 5))
        app.buttons["nav.discovery"].tap()
        XCTAssertTrue(app.activityIndicators["cat.loading"].waitForExistence(timeout: 5))
    }

    func testEmptyStateIsShownAfterReset() {
        let app = launchApp(scenario: "success", reset: true)

        app.buttons["nav.favorites"].tap()

        XCTAssertTrue(element("favorites.empty", in: app).waitForExistence(timeout: 5))
        XCTAssertTrue(favoriteIDsTopToBottom(in: app).isEmpty)
    }

    func testAddIsIdempotentKeepsOrderAndRemoveWorks() {
        let app = launchApp(scenario: "success", reset: true)
        waitForCat("milo", in: app)

        app.buttons["cat.favorite"].tap()
        app.buttons["cat.favorite"].tap()
        app.buttons["cat.next"].tap()
        waitForCat("luna", in: app)
        app.buttons["cat.favorite"].tap()
        app.buttons["cat.next"].tap()
        waitForCat("leo", in: app)
        app.buttons["cat.favorite"].tap()
        app.buttons["nav.favorites"].tap()

        let milo = element("favorite.milo", in: app)
        XCTAssertTrue(milo.waitForExistence(timeout: 5))
        XCTAssertEqual(milo.value as? String, "milo")
        XCTAssertEqual(favoriteIDsTopToBottom(in: app), ["milo", "luna", "leo"])
        XCTAssertFalse(element("favorites.empty", in: app).exists)

        app.buttons["favorite.remove.luna"].tap()

        waitForDisappearance(element("favorite.luna", in: app))
        XCTAssertEqual(favoriteIDsTopToBottom(in: app), ["milo", "leo"])
    }

    func testRemoveThenSaveAgainAppendsToEnd() {
        let app = launchApp(scenario: "success", reset: true)
        waitForCat("milo", in: app)
        app.buttons["cat.favorite"].tap()
        app.buttons["cat.next"].tap()
        waitForCat("luna", in: app)
        app.buttons["cat.favorite"].tap()

        app.buttons["nav.favorites"].tap()
        app.buttons["favorite.remove.luna"].tap()
        waitForDisappearance(element("favorite.luna", in: app))
        app.buttons["nav.discovery"].tap()
        app.buttons["cat.favorite"].tap()
        app.buttons["nav.favorites"].tap()

        XCTAssertTrue(element("favorite.luna", in: app).waitForExistence(timeout: 5))
        XCTAssertEqual(favoriteIDsTopToBottom(in: app), ["milo", "luna"])
    }

    func testRemovingLastFavoriteShowsEmptyState() {
        let app = launchApp(scenario: "success", reset: true)
        waitForCat("milo", in: app)
        app.buttons["cat.favorite"].tap()
        app.buttons["nav.favorites"].tap()

        app.buttons["favorite.remove.milo"].tap()

        XCTAssertTrue(element("favorites.empty", in: app).waitForExistence(timeout: 5))
    }

    func testNavigationPreservesDiscoveryWithoutNewRequest() {
        let app = launchApp(scenario: "success", reset: true)
        waitForCat("milo", in: app)
        app.buttons["cat.next"].tap()
        waitForCat("luna", in: app)

        app.buttons["nav.favorites"].tap()
        XCTAssertTrue(element("favorites.empty", in: app).waitForExistence(timeout: 5))
        app.buttons["nav.discovery"].tap()

        XCTAssertTrue(app.staticTexts["cat.name"].waitForExistence(timeout: 2))
        XCTAssertEqual(app.staticTexts["cat.name"].value as? String, "luna")
        XCTAssertFalse(app.activityIndicators["cat.loading"].exists)
        app.buttons["nav.favorites"].tap()
        XCTAssertTrue(element("favorites.empty", in: app).waitForExistence(timeout: 5))
    }

    func testFavoritesSurviveRelaunchAndRemovedStayRemoved() {
        let app = launchApp(scenario: "success", reset: true)
        waitForCat("milo", in: app)
        app.buttons["cat.favorite"].tap()
        app.buttons["cat.next"].tap()
        waitForCat("luna", in: app)
        app.buttons["cat.favorite"].tap()

        relaunch(app)
        app.buttons["nav.favorites"].tap()

        XCTAssertTrue(element("favorite.milo", in: app).waitForExistence(timeout: 5))
        XCTAssertEqual(favoriteIDsTopToBottom(in: app), ["milo", "luna"])

        app.buttons["favorite.remove.milo"].tap()
        waitForDisappearance(element("favorite.milo", in: app))
        relaunch(app)
        app.buttons["nav.favorites"].tap()

        XCTAssertTrue(element("favorite.luna", in: app).waitForExistence(timeout: 5))
        XCTAssertFalse(element("favorite.milo", in: app).exists)
        XCTAssertEqual(favoriteIDsTopToBottom(in: app), ["luna"])
    }

    func testResetClearsSavedFavorites() {
        let app = launchApp(scenario: "success", reset: true)
        waitForCat("milo", in: app)
        app.buttons["cat.favorite"].tap()

        app.terminate()
        launchApp(app, scenario: "success", reset: true)
        app.buttons["nav.favorites"].tap()

        XCTAssertTrue(element("favorites.empty", in: app).waitForExistence(timeout: 5))
    }
}
