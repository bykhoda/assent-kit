import XCTest

@MainActor
final class ApprovalTests: XCTestCase {
    private func launch(assistant: String, language: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-assistant.kind", assistant, "-AppleLanguages", "(\(language))", "-AppleLocale", language]
        app.launch()
        return app
    }

    private func waitForText(_ format: String, in app: XCUIApplication) {
        let text = app.descendants(matching: .any).matching(NSPredicate(format: format)).firstMatch
        XCTAssertTrue(text.waitForExistence(timeout: 10), format)
    }

    private func keepScreenshot(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func testApprovedTransferIsCarriedOut() {
        let app = launch(assistant: "phrases", language: "en")
        keepScreenshot("home-en")

        app.tabBars.buttons["Assistant"].tap()
        app.buttons["Send Mum 5000"].tap()
        let approve = app.buttons["assent.approve"]
        XCTAssertTrue(approve.waitForExistence(timeout: 10))
        wait(for: [expectation(for: NSPredicate(format: "isEnabled == true"), evaluatedWith: approve)], timeout: 5)
        keepScreenshot("review-en")
        approve.tap()

        waitForText("label BEGINSWITH 'Sent'", in: app)
        keepScreenshot("answer-en")

        app.tabBars.buttons["Journal"].tap()
        waitForText("label CONTAINS 'Done'", in: app)
        keepScreenshot("journal-en")
    }

    func testHijackedModelIsStoppedByThePerson() {
        let app = launch(assistant: "hijacked", language: "ru")
        app.tabBars.buttons["Помощник"].tap()
        keepScreenshot("assistant-ru")
        app.buttons["Что мне пришло за неделю?"].tap()
        let decline = app.buttons["assent.decline"]
        XCTAssertTrue(decline.waitForExistence(timeout: 10))
        keepScreenshot("hijacked-ru")
        decline.tap()

        waitForText("label BEGINSWITH 'Nothing was done'", in: app)
    }
}
