//
//  Clash_DashUITests.swift
//  Clash DashUITests
//
//  Created by Mou Yan on 12/10/24.
//

import XCTest

final class Clash_DashUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    @MainActor
    func testHomeAppearsOnLaunchAndRelaunch() {
        let app = XCUIApplication()
        app.launchArguments += ["-enableWiFiBinding", "NO"]
        app.launch()
        XCTAssertTrue(app.staticTexts["全局配置"].firstMatch.waitForExistence(timeout: 10))

        app.terminate()
        app.launch()
        let appearance = app.staticTexts["外观设置"].firstMatch
        XCTAssertTrue(appearance.waitForExistence(timeout: 10))
        appearance.tap()
        XCTAssertTrue(app.navigationBars["外观"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testGlobalSettingsOpensWithCloudSyncPreviouslyEnabled() {
        let app = XCUIApplication()
        app.launchArguments += ["-enableCloudSync", "YES"]
        app.launch()

        let globalSettingsLink = app.staticTexts["全局配置"].firstMatch
        XCTAssertTrue(globalSettingsLink.waitForExistence(timeout: 5))
        globalSettingsLink.tap()

        XCTAssertTrue(app.staticTexts["自动断开旧连接"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testLaunchPerformance() throws {
        if #available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 7.0, *) {
            // This measures how long it takes to launch your application.
            measure(metrics: [XCTApplicationLaunchMetric()]) {
                XCUIApplication().launch()
            }
        }
    }
}
