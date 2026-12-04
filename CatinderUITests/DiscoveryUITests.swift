import XCTest

final class DiscoveryUITests: XCTestCase {

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    func testLoadingStateHidesCatAndBlocksButtons() {
        let app = launchApp(scenario: "loading", reset: true)

        XCTAssertTrue(app.activityIndicators["cat.loading"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.images["cat.image"].exists)
        XCTAssertFalse(app.staticTexts["cat.name"].exists)
        XCTAssertFalse(app.buttons["cat.next"].isHittable)
        XCTAssertFalse(app.buttons["cat.favorite"].isHittable)
    }

    func testFirstCatIsMiloWithImage() {
        let app = launchApp(scenario: "success", reset: true)

        waitForCat("milo", in: app)

        XCTAssertTrue(app.images["cat.image"].exists)
        XCTAssertFalse(app.activityIndicators["cat.loading"].exists)
        XCTAssertTrue(app.buttons["cat.next"].isHittable)
        XCTAssertTrue(app.buttons["cat.favorite"].isHittable)
    }

    func testNextShowsLunaLeoThenMilo() {
        let app = launchApp(scenario: "success", reset: true)
        waitForCat("milo", in: app)

        for expected in ["luna", "leo", "milo"] {
            app.buttons["cat.next"].tap()
            waitForCat(expected, in: app)
        }
    }

    func testFailFirstShowsErrorAndRetryReturnsMilo() {
        let app = launchApp(scenario: "fail-first", reset: true)

        XCTAssertTrue(app.staticTexts["cat.error"].waitForExistence(timeout: 10))
        let retry = app.buttons["cat.retry"]
        XCTAssertTrue(retry.isHittable)
        XCTAssertFalse(app.staticTexts["cat.name"].exists)
        XCTAssertFalse(app.buttons["cat.next"].isHittable)

        retry.tap()

        waitForCat("milo", in: app)
        XCTAssertFalse(app.staticTexts["cat.error"].exists)
        XCTAssertFalse(app.buttons["cat.retry"].exists)
    }
}
