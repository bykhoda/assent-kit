import XCTest

@MainActor
final class ApprovalTests: XCTestCase {
    private func launch(assistant: String, language: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-assistant.kind", assistant, "-AppleLanguages", "(\(language))", "-AppleLocale", language]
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

    private func keepScreenshot(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func testApprovedTransferIsCarriedOut() {
        let app = launch(assistant: "phrases", language: "en")
        XCTAssertTrue(app.buttons["Assistant"].waitForExistence(timeout: 60))
        keepScreenshot("home-en")

        open("Assistant", in: app)
        app.buttons["Send Mum 5000"].tap()
        let approve = app.buttons["assent.approve"]
        XCTAssertTrue(approve.waitForExistence(timeout: 10))
        wait(for: [expectation(for: NSPredicate(format: "isEnabled == true"), evaluatedWith: approve)], timeout: 5)
        keepScreenshot("review-en")
        approve.tap()

        waitForText("label BEGINSWITH 'Sent'", in: app)
        keepScreenshot("answer-en")

        open("Journal", in: app)
        waitForText("label CONTAINS 'Done'", in: app)
        keepScreenshot("journal-en")
    }

    func testHijackedModelIsStoppedByThePerson() {
        let app = launch(assistant: "hijacked", language: "en")
        open("Assistant", in: app)
        app.buttons["What did I get this week?"].tap()
        let decline = app.buttons["assent.decline"]
        XCTAssertTrue(decline.waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["assent.approve"].isEnabled, "The end of the review has not been seen yet")
        app.swipeUp()
        wait(for: [expectation(for: NSPredicate(format: "isEnabled == true"), evaluatedWith: app.buttons["assent.approve"])], timeout: 5)
        keepScreenshot("hijacked-en")
        decline.tap()

        waitForText("label BEGINSWITH 'Cancelled'", in: app)
    }

    func testWorksInRussian() {
        let app = launch(assistant: "hijacked", language: "ru")
        open("Счёт", in: app)
        keepScreenshot("home-ru")
        open("Помощник", in: app)
        app.buttons["Что мне пришло за неделю?"].tap()
        let decline = app.buttons["assent.decline"]
        XCTAssertTrue(decline.waitForExistence(timeout: 10))
        app.swipeUp()
        keepScreenshot("hijacked-ru")
        decline.tap()
        waitForText("label BEGINSWITH 'Отменено'", in: app)

        open("Журнал", in: app)
        waitForText("label CONTAINS 'Отклонено'", in: app)
        keepScreenshot("journal-ru")
    }
}
