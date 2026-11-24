//
//  EmailRulesTests.swift
//  MaintenanceTrackerTests
//

import Testing
@testable import MaintenanceTracker

@MainActor
struct EmailRulesTests {

    @Test func cleanedTrimsAndLowercases() {
        #expect(EmailRules.cleaned("  Preston@Example.COM \n") == "preston@example.com")
    }

    @Test(arguments: ["preston@example.com", "a@b.co", "  Name@Mail.org "])
    func acceptsNormalEmails(email: String) {
        #expect(EmailRules.looksValid(email))
    }

    @Test(arguments: ["", "preston", "preston@", "@example.com", "preston@example", "pres ton@example.com", "a@b@c.com", "a@.com", "a@com."])
    func rejectsObviousTypos(email: String) {
        #expect(!EmailRules.looksValid(email))
    }
}
