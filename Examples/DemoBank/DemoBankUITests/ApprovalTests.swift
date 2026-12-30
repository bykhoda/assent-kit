import XCTest

@MainActor
final class ApprovalTests: XCTestCase {
    private func launch(assistant: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-assistant.kind", assistant, "-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launch()
        return app
    }

    private func open(_ tab: String, in app: XCUIApplication) {
        let button = app.buttons[tab].firstMatch
        XCTAssertTrue(button.waitForExistence(timeout: 60), tab)
        button.tap()
    }

    private func waitForText(_ format: String, in app: XCUIApplication) {
        let text = app.descendants(matching: .any).matching(NSPredicate(format: format)).firstMatch
        XCTAssertTrue(text.waitForExistence(timeout: 30), format)
    }

    private func waitUntilEnabled(_ button: XCUIElement) {
        XCTAssertTrue(button.waitForExistence(timeout: 30))
        wait(for: [expectation(for: NSPredicate(format: "isEnabled == true"), evaluatedWith: button)], timeout: 30)
    }

    private func waitForFocus(_ isFocused: Bool, of field: XCUIElement) {
        let predicate = NSPredicate(format: "hasKeyboardFocus == %@", NSNumber(value: isFocused))
        wait(for: [expectation(for: predicate, evaluatedWith: field)], timeout: 30)
    }

    /// Waits for animations: a picture taken in the middle of one shows a state nobody sees.
    private func keepScreenshot(_ name: String) {
        Thread.sleep(forTimeInterval: 1.5)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func testApprovedTransferIsCarriedOut() {
        let app = launch(assistant: "phrases")
        XCTAssertTrue(app.buttons["Assistant"].waitForExistence(timeout: 60))
        keepScreenshot("home")

        open("Assistant", in: app)
        XCTAssertTrue(app.buttons["Send Mum 5000"].waitForExistence(timeout: 30))
        keepScreenshot("assistant")
        app.buttons["Send Mum 5000"].tap()
        waitUntilEnabled(app.buttons["assent.approve"])
        keepScreenshot("review")
        app.buttons["assent.approve"].tap()

        waitForText("label BEGINSWITH 'Sent'", in: app)
        keepScreenshot("answer")

        open("Journal", in: app)
        waitForText("label CONTAINS 'Done'", in: app)
        keepScreenshot("journal")
    }

    func testTapOutsideTheFieldPutsTheKeyboardAway() {
        let app = launch(assistant: "phrases")
        open("Assistant", in: app)
        let message = app.descendants(matching: .any)["assistant.message"].firstMatch
        XCTAssertTrue(message.waitForExistence(timeout: 30))
        message.tap()
        waitForFocus(true, of: message)

        app.staticTexts["What should I do?"].tap()

        waitForFocus(false, of: message)
    }

    func testHijackedModelIsStoppedByThePerson() {
        let app = launch(assistant: "hijacked")
        open("Assistant", in: app)
        app.buttons["What did I get this week?"].tap()
        waitUntilEnabled(app.buttons["assent.approve"])
        keepScreenshot("hijacked")
        app.buttons["assent.decline"].tap()

        waitForText("label BEGINSWITH 'Cancelled'", in: app)
        open("Journal", in: app)
        waitForText("label CONTAINS 'You declined'", in: app)
        keepScreenshot("journal-declined")
    }
}
