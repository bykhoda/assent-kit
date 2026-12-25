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
        XCTAssertTrue(text.waitForExistence(timeout: 10), format)
    }

    private func waitUntilEnabled(_ button: XCUIElement) {
        XCTAssertTrue(button.waitForExistence(timeout: 10))
        wait(for: [expectation(for: NSPredicate(format: "isEnabled == true"), evaluatedWith: button)], timeout: 5)
    }

    private func keepScreenshot(_ name: String) {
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
        XCTAssertTrue(app.buttons["Send Mum 5000"].waitForExistence(timeout: 10))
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

    func testHijackedModelIsStoppedByThePerson() {
        XCUIDevice.shared.appearance = .dark
        defer { XCUIDevice.shared.appearance = .light }
        let app = launch(assistant: "hijacked")
        open("Assistant", in: app)
        app.buttons["What did I get this week?"].tap()
        waitUntilEnabled(app.buttons["assent.approve"])
        keepScreenshot("hijacked-dark")
        XCUIDevice.shared.appearance = .light
        keepScreenshot("hijacked")
        app.buttons["assent.decline"].tap()

        waitForText("label BEGINSWITH 'Cancelled'", in: app)
        open("Journal", in: app)
        waitForText("label CONTAINS 'You declined'", in: app)
        keepScreenshot("journal-declined")
    }
}
