//
//  UITestHelpers.swift
//  MaintenanceTrackerUITests
//
//  Small helpers so the UI tests read like the steps a person would take.
//

import XCTest

extension XCUIApplication {
    /// Signs in with the test account, unless the app is already signed in.
    func signIn(email: String, password: String) {
        let emailField = textFields["Email"]
        guard emailField.waitForExistence(timeout: 10) else {
            return  // already signed in
        }
        emailField.tap()
        emailField.typeText(email)
        secureTextFields["Password"].tap()
        secureTextFields["Password"].typeText(password)
        buttons["Sign In"].tap()
    }

    /// Types into the text field with this label. Some fields' labels include the row
    /// title too ("Every, Repeat every how many months"), so a partial match also works.
    func type(_ text: String, into label: String, file: StaticString = #filePath, line: UInt = #line) {
        let exactMatch = textFields[label].firstMatch
        let field = exactMatch.exists ? exactMatch : textFields.matching(NSPredicate(format: "label CONTAINS %@", label)).firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 5), "No text field labeled \(label)", file: file, line: line)
        field.tap()
        field.typeText(text)
    }

    /// The Garage card for a vehicle. Its label starts with the vehicle's name.
    func vehicleCard(named name: String) -> XCUIElement {
        buttons.matching(NSPredicate(format: "label BEGINSWITH %@", name)).firstMatch
    }

    /// The test account from the environment. Tests are skipped when it isn't set,
    /// so the account's password never has to be committed.
    static func testAccount() throws -> (email: String, password: String) {
        let environment = ProcessInfo.processInfo.environment
        guard let email = environment["LOGBOOK_TEST_EMAIL"], let password = environment["LOGBOOK_TEST_PASSWORD"] else {
            throw XCTSkip("Set LOGBOOK_TEST_EMAIL and LOGBOOK_TEST_PASSWORD to run the UI tests.")
        }
        return (email, password)
    }
}

extension XCUIElement {
    /// Waits for the element and fails the test with a clear message if it never appears.
    @discardableResult
    func waitToAppear(timeout: TimeInterval = 10, file: StaticString = #filePath, line: UInt = #line) -> XCUIElement {
        XCTAssertTrue(waitForExistence(timeout: timeout), "\(self) never appeared", file: file, line: line)
        return self
    }
}
