import XCTest

/// Opens and closes the real software keyboard over the shell's web view and checks where the composer lands.
final class KeyboardTests: XCTestCase {
    private func cycle(port: Int, strict: Bool) {
        continueAfterFailure = true
        let app = XCUIApplication()
        app.launchArguments = ["-server.url", "http://127.0.0.1:\(port)", "-server.token", "test",
                               "-notifications.asked.v1", "YES", "-standby.enabled", "NO"]
        app.launch()
        let field = app.webViews.textViews.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 30), "composer missing")
        let height = app.windows.firstMatch.frame.height
        func wait(_ ok: @escaping () -> Bool) -> Bool {
            let end = Date().addingTimeInterval(8)
            while Date() < end { if ok() { return true }; RunLoop.current.run(until: Date().addingTimeInterval(0.1)) }
            return ok()
        }
        for round in 1...4 {
            if round == 3 { app.webViews.firstMatch.swipeDown() }
            field.tap()
            let keyboard = app.keyboards.firstMatch
            let shown = keyboard.waitForExistence(timeout: 10)
            let next = app.buttons["Continue"]
            if next.exists { next.tap() }
            let above = shown && wait { field.frame.maxY <= keyboard.frame.minY + 2 && field.frame.maxY > keyboard.frame.minY - 120 }
            print("KB port=\(port) round=\(round) open shown=\(shown) above=\(above) field=\(field.frame) keyboard=\(shown ? keyboard.frame : .zero)")
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.25)).tap()
            let gone = wait { !keyboard.exists }
            let down = wait { field.frame.maxY > height - 60 }
            print("KB port=\(port) round=\(round) closed gone=\(gone) down=\(down) field=\(field.frame) window=\(height)")
            if strict { XCTAssertTrue(shown && above && gone && down, "round \(round)") }
        }
        let shot = XCTAttachment(screenshot: app.screenshot()); shot.lifetime = .keepAlways; add(shot)
    }
    func testDirect() { cycle(port: 8765, strict: true) }
    /// The variant that was withdrawn: recorded, not asserted.
    func testVariable() { cycle(port: 8766, strict: false) }
}
