
import XCTest

@MainActor
final class EscalaUITests: XCTestCase {

    override func setUpWithError() throws {

        continueAfterFailure = false
    }

    func testAppLaunchesAndDisplaysMainTabs() throws {

        let app = XCUIApplication()

        app.launch()

        let dashboardTab = app.tabBars.buttons["Dashboard"]
        let activitiesTab = app.tabBars.buttons["Activities"]
        let peopleTab = app.tabBars.buttons["People"]
        let assignmentsTab = app.tabBars.buttons["Assignments"]
        let historyTab = app.tabBars.buttons["History"]

        XCTAssertTrue(
            dashboardTab.waitForExistence(timeout: 10),
            "Dashboard tab should be visible."
        )

        XCTAssertTrue(activitiesTab.exists)
        XCTAssertTrue(peopleTab.exists)
        XCTAssertTrue(assignmentsTab.exists)
        XCTAssertTrue(historyTab.exists)
    }

    func testMainTabsCanBeOpened() throws {

        let app = XCUIApplication()

        app.launch()

        let peopleTab = app.tabBars.buttons["People"]
        let activitiesTab = app.tabBars.buttons["Activities"]
        let assignmentsTab = app.tabBars.buttons["Assignments"]
        let historyTab = app.tabBars.buttons["History"]

        XCTAssertTrue(
            peopleTab.waitForExistence(timeout: 10)
        )

        peopleTab.tap()

        XCTAssertTrue(
            app.navigationBars["People"].waitForExistence(timeout: 5)
        )

        activitiesTab.tap()

        XCTAssertTrue(
            app.navigationBars["Activities"].waitForExistence(timeout: 5)
        )

        assignmentsTab.tap()

        XCTAssertTrue(
            app.navigationBars["Assignments"].waitForExistence(timeout: 5)
        )

        historyTab.tap()

        XCTAssertTrue(
            app.navigationBars["History"].waitForExistence(timeout: 5)
        )
    }
}
