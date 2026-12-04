import XCTest

extension XCTestCase {

    @discardableResult
    func launchApp(_ app: XCUIApplication = XCUIApplication(), scenario: String, reset: Bool) -> XCUIApplication {
        app.launchEnvironment["CATINDER_SCENARIO"] = scenario
        app.launchEnvironment["CATINDER_RESET"] = reset ? "1" : nil
        app.launch()
        return app
    }

    func relaunch(_ app: XCUIApplication, scenario: String = "success") {
        app.terminate()
        launchApp(app, scenario: scenario, reset: false)
    }

    func element(_ identifier: String, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any)[identifier]
    }

    func waitForCat(_ id: String, in app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line) {
        let name = app.staticTexts["cat.name"]
        let predicate = NSPredicate(format: "exists == true AND value == %@", id)
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: name)
        let result = XCTWaiter().wait(for: [expectation], timeout: 10)
        if result != .completed {
            let shot = XCTAttachment(screenshot: app.screenshot())
            shot.lifetime = .keepAlways
            add(shot)
        }
        XCTAssertEqual(result, .completed, "Expected cat \(id) on screen", file: file, line: line)
    }

    func waitForDisappearance(_ element: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        let expectation = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: element)
        XCTAssertEqual(XCTWaiter().wait(for: [expectation], timeout: 5), .completed,
                       "Expected element to disappear", file: file, line: line)
    }

    func favoriteIDsTopToBottom(in app: XCUIApplication) -> [String] {
        app.cells.allElementsBoundByIndex
            .filter { $0.identifier.hasPrefix("favorite.") }
            .sorted { $0.frame.minY < $1.frame.minY }
            .compactMap { $0.value as? String }
    }
}
