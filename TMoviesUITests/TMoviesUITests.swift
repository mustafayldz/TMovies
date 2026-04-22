//
//  TMoviesUITests.swift
//  TMoviesUITests
//
//  Created by Mustafa yıldız on 2026-04-20.
//

import XCTest

final class TMoviesUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    // 1. App açılıyor mu + liste var mı
    func test_appLaunch_showsList() throws {
        let app = XCUIApplication()
        app.launch()

        let table = app.tables.firstMatch
        XCTAssertTrue(table.waitForExistence(timeout: 10))

        let firstCell = table.cells.firstMatch
        XCTAssertTrue(firstCell.waitForExistence(timeout: 10))
    }

    // 2. Filme tıklayınca detail açılıyor mu
    func test_tapMovie_opensDetail() throws {
        let app = XCUIApplication()
        app.launch()

        let table = app.tables.firstMatch
        XCTAssertTrue(table.waitForExistence(timeout: 10))

        let firstCell = table.cells.firstMatch
        XCTAssertTrue(firstCell.waitForExistence(timeout: 10))

        firstCell.tap()

        let overview = app.staticTexts["Overview"]
        XCTAssertTrue(overview.waitForExistence(timeout: 10))
    }

    // 3. Scroll çalışıyor mu
    func test_scroll_doesNotCrash() throws {
        let app = XCUIApplication()
        app.launch()

        let table = app.tables.firstMatch
        XCTAssertTrue(table.waitForExistence(timeout: 10))

        table.swipeUp()
        table.swipeUp()
        table.swipeUp()

        XCTAssertTrue(table.exists)
    }
}
