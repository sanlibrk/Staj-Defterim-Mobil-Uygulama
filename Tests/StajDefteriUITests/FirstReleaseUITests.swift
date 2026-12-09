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
        focusByTapping(student, in: app)
        student.typeText("X")
        try dismissByDraggingKeyboard(app)
        XCTAssertTrue((student.value as? String)?.contains("X") == true)
        focusByTapping(student, in: app)
        app.buttons["Vazgeç"].tap()
        app.buttons["Değişiklikleri sil"].tap()

        let dailyEntry = app.buttons["journal-entry-2026-11-03"]
        XCTAssertTrue(dailyEntry.waitForExistence(timeout: 5))
        dailyEntry.tap()
        let text = app.textViews["Ne yaptım"]
        XCTAssertTrue(text.waitForExistence(timeout: 5))
        focusByTapping(text, in: app)
        text.typeText(" UI KAYIT")
        try dismissByDraggingKeyboard(app)
        XCTAssertTrue((text.value as? String)?.contains("UI KAYIT") == true)
        app.buttons["Kaydet"].tap()

        XCTAssertTrue(app.buttons["Tek gün seç"].waitForExistence(timeout: 10))
        dailyEntry.tap()
        XCTAssertTrue(app.textViews["Ne yaptım"].waitForExistence(timeout: 10))
        XCTAssertTrue((app.textViews["Ne yaptım"].value as? String)?.contains("UI KAYIT") == true)
        focusByTapping(app.textViews["Ne yaptım"], in: app)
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

    private func focusByTapping(_ control: XCUIElement, in app: XCUIApplication) {
        XCTAssertTrue(control.isHittable)
        control.tap()
        let keyboard = app.keyboards.firstMatch
        if !keyboard.waitForExistence(timeout: 5) {
            // A runner can lose the first pointer after a slow modal presentation.
            control.coordinate(withNormalizedOffset: CGVector(dx: 0.20, dy: 0.50)).tap()
        }
        if !keyboard.waitForExistence(timeout: 8) {
            let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
            screenshot.name = "Editor after tap without software keyboard"
            screenshot.lifetime = .keepAlways
            add(screenshot)
            XCTFail("Tapping a real text field must show the software keyboard")
        }
    }

    private func dismissByDraggingKeyboard(_ app: XCUIApplication) throws {
        let keyboard = app.keyboards.firstMatch
        XCTAssertTrue(keyboard.waitForExistence(timeout: 5))
        let frame = keyboard.frame
        XCTAssertFalse(frame.isEmpty)
        let before = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        before.name = "Keyboard before drag"
        before.lifetime = .keepAlways
        add(before)
        let prefix = "native-form-keyboard-top:"
        let form = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH %@", prefix)).firstMatch
        XCTAssertTrue(form.waitForExistence(timeout: 8))
        let formFrame = form.frame
        let keyboardTop = try XCTUnwrap(Double(form.identifier.dropFirst(prefix.count)))
        XCTAssertLessThanOrEqual(abs(CGFloat(keyboardTop) - frame.minY), 80)
        let actualEdgeY = min(formFrame.maxY, CGFloat(keyboardTop))
        XCTAssertGreaterThan(actualEdgeY - formFrame.minY, 40)
        XCTAssertLessThanOrEqual(CGFloat(keyboardTop) - actualEdgeY, 24, "The existing form must reach the keyboard edge")
        let origin = app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0))
        let start = origin.withOffset(CGVector(
            dx: formFrame.midX - app.frame.minX,
            dy: actualEdgeY - 8 - app.frame.minY
        ))
        let end = origin.withOffset(CGVector(
            dx: formFrame.midX - app.frame.minX,
            dy: frame.minY - app.frame.minY + frame.height * 0.96
        ))
        start.press(forDuration: 0.04, thenDragTo: end)
        let disappears = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: keyboard)
        let result = XCTWaiter.wait(for: [disappears], timeout: 10)
        if result != .completed {
            let after = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
            after.name = "Keyboard after drag"
            after.lifetime = .keepAlways
            add(after)
            print("Keyboard before drag: \(frame); current: \(keyboard.frame); real keyboard top: \(keyboardTop); form frame: \(formFrame); app: \(app.frame)")
        }
        XCTAssertEqual(result, .completed, "A drag starting at the keyboard’s actual upper edge should dismiss it")
    }

    private func checkWordReadyAndDismiss(_ app: XCUIApplication) throws {
        let ready = app.staticTexts["Word belgesi hazır"]
        XCTAssertTrue(ready.waitForExistence(timeout: 12))
        XCTAssertTrue(app.buttons["Paylaş veya kaydet"].exists)
        app.buttons["Bitti"].tap()
    }
}
