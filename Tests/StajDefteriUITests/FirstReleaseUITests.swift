import CoreGraphics
import XCTest

@MainActor
final class FirstReleaseUITests: XCTestCase {
    func testWordExportsThroughBothChoices() throws {
        let app = openInternship()
        let selectDay = app.buttons["Tek gün seç"]
        XCTAssertTrue(selectDay.waitForExistence(timeout: 8))
        selectDay.tap()
        let selected = app.buttons["daily-word-2026-11-03"]
        XCTAssertTrue(selected.waitForExistence(timeout: 5))
        selected.tap()
        try checkWordReadyAndDismiss(app)

        app.navigationBars.buttons.element(boundBy: 0).tap()
        let all = app.buttons["Tüm stajı Word’e aktar"]
        XCTAssertTrue(all.waitForExistence(timeout: 5))
        all.tap()
        try checkWordReadyAndDismiss(app)
        // CI subsequently verifies both files written to the app container.
    }

    func testDragToDismissPreservesShortAndLongEdits() throws {
        let app = openInternship()
        let edit = app.buttons["Staj bilgilerini düzenle"]
        XCTAssertTrue(edit.waitForExistence(timeout: 5))
        edit.tap()
        let student = app.textFields["Ad soyad"]
        XCTAssertTrue(student.waitForExistence(timeout: 5))
        student.tap()
        student.typeText("X")
        try dismissByDraggingKeyboard(app)
        XCTAssertTrue((student.value as? String)?.contains("X") == true)
        student.tap()
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 5))
        app.buttons["Vazgeç"].tap()
        app.buttons["Değişiklikleri sil"].tap()

        let dailyEntry = app.buttons["journal-entry-2026-11-03"]
        XCTAssertTrue(dailyEntry.waitForExistence(timeout: 5))
        dailyEntry.tap()
        let text = app.textViews["Ne yaptım"]
        XCTAssertTrue(text.waitForExistence(timeout: 5))
        text.tap()
        text.typeText(" UI KAYIT")
        try dismissByDraggingKeyboard(app)
        XCTAssertTrue((text.value as? String)?.contains("UI KAYIT") == true)
        app.buttons["Kaydet"].tap()

        XCTAssertTrue(app.buttons["Tek gün seç"].waitForExistence(timeout: 10))
        dailyEntry.tap()
        XCTAssertTrue(app.textViews["Ne yaptım"].waitForExistence(timeout: 10))
        XCTAssertTrue((app.textViews["Ne yaptım"].value as? String)?.contains("UI KAYIT") == true)
    }

    private func openInternship() -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments += ["-AppleLanguages", "(tr)", "-AppleLocale", "tr_TR"]
        app.launch()

        let internship = app.staticTexts["Mavi Lab"]
        XCTAssertTrue(internship.waitForExistence(timeout: 10))
        internship.tap()

        return app
    }

    private func dismissByDraggingKeyboard(_ app: XCUIApplication) throws {
        let keyboard = app.keyboards.firstMatch
        XCTAssertTrue(keyboard.waitForExistence(timeout: 5))
        let frame = keyboard.frame
        XCTAssertFalse(frame.isEmpty)
        let origin = app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0))
        let relativeX = frame.midX - app.frame.minX
        let relativeY = frame.minY - app.frame.minY
        let start = origin.withOffset(CGVector(dx: relativeX, dy: relativeY - 14))
        let end = origin.withOffset(CGVector(dx: relativeX, dy: relativeY + frame.height * 0.96))
        start.press(forDuration: 0.04, thenDragTo: end)
        let disappears = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: keyboard)
        XCTAssertEqual(XCTWaiter.wait(for: [disappears], timeout: 10), .completed)
    }

    private func checkWordReadyAndDismiss(_ app: XCUIApplication) throws {
        let ready = app.staticTexts["Word belgesi hazır"]
        XCTAssertTrue(ready.waitForExistence(timeout: 12))
        XCTAssertTrue(app.buttons["Paylaş veya kaydet"].exists)
        app.buttons["Bitti"].tap()
    }
}
