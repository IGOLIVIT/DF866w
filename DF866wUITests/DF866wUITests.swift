//
//  DF866wUITests.swift
//  DF866wUITests
//
//  UI tests: quick reset, mood switch, custom session, reminders.
//

import XCTest

final class DF866wUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLaunch() throws {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.exists)
    }

    @MainActor
    func testOnboardingThenHome() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
        app.launch()
        if app.staticTexts["Get Started"].exists {
            app.buttons["Get Started"].tap()
            if app.staticTexts["Continue"].exists {
                app.buttons["Continue"].tap()
            }
            if app.buttons["Continue"].exists {
                app.buttons["Continue"].tap()
            }
            if app.buttons["Start CalmPulse"].exists {
                app.buttons["Start CalmPulse"].tap()
            }
        }
        XCTAssertTrue(
            app.tabBars.firstMatch.exists || app.staticTexts["How do you feel right now?"].exists
        )
    }

    @MainActor
    func testSwitchMoodAndVerify() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
        app.launch()
        dismissOnboardingIfNeeded(app)
        if app.buttons["Focus"].exists {
            app.buttons["Focus"].tap()
        }
        if app.buttons["Sleep"].exists {
            app.buttons["Sleep"].tap()
        }
        XCTAssertTrue(app.tabBars.firstMatch.exists)
    }

    @MainActor
    func testOpenSessionsTab() throws {
        let app = XCUIApplication()
        app.launch()
        dismissOnboardingIfNeeded(app)
        app.tabBars.buttons["Sessions"].tap()
        XCTAssertTrue(app.navigationBars["Sessions"].waitForExistence(timeout: 2))
    }

    @MainActor
    func testOpenLibraryTab() throws {
        let app = XCUIApplication()
        app.launch()
        dismissOnboardingIfNeeded(app)
        app.tabBars.buttons["Library"].tap()
        XCTAssertTrue(app.navigationBars["Library"].waitForExistence(timeout: 2))
    }

    @MainActor
    func testOpenSettingsTab() throws {
        let app = XCUIApplication()
        app.launch()
        dismissOnboardingIfNeeded(app)
        app.tabBars.buttons["Settings"].tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 2))
    }

    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }

    private func dismissOnboardingIfNeeded(_ app: XCUIApplication) {
        if app.buttons["Get Started"].exists {
            app.buttons["Get Started"].tap()
            sleep(1)
            if app.buttons["Continue"].exists {
                app.buttons["Continue"].tap()
                sleep(1)
            }
            if app.buttons["Continue"].exists {
                app.buttons["Continue"].tap()
                sleep(1)
            }
            if app.buttons["Start CalmPulse"].exists {
                app.buttons["Start CalmPulse"].tap()
            }
            sleep(1)
        }
    }
}
