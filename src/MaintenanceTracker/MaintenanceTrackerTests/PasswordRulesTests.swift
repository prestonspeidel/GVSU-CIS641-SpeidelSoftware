//
//  PasswordRulesTests.swift
//  MaintenanceTrackerTests
//

import Testing
@testable import MaintenanceTracker

@MainActor
struct PasswordRulesTests {

    @Test func requiresEightCharacters() {
        #expect(!PasswordRules(password: "abc1234", confirmation: "").hasMinimumLength)
        #expect(PasswordRules(password: "abcd1234", confirmation: "").hasMinimumLength)
    }

    @Test func requiresANumber() {
        #expect(!PasswordRules(password: "abcdefgh", confirmation: "").hasNumber)
        #expect(PasswordRules(password: "abcdefg8", confirmation: "").hasNumber)
    }

    @Test func passwordsMustMatch() {
        #expect(PasswordRules(password: "logbook1", confirmation: "logbook1").passwordsMatch)
        #expect(!PasswordRules(password: "logbook1", confirmation: "logbook2").passwordsMatch)
    }

    @Test func emptyPasswordsDoNotCountAsMatching() {
        #expect(!PasswordRules(password: "", confirmation: "").passwordsMatch)
    }

    @Test func mismatchMessageWaitsForConfirmation() {
        #expect(!PasswordRules(password: "logbook1", confirmation: "").showsMismatch)
        #expect(PasswordRules(password: "logbook1", confirmation: "log").showsMismatch)
        #expect(!PasswordRules(password: "logbook1", confirmation: "logbook1").showsMismatch)
    }

    @Test func allMetOnlyWhenEveryRulePasses() {
        #expect(PasswordRules(password: "logbook1", confirmation: "logbook1").allMet)
        #expect(!PasswordRules(password: "logbook", confirmation: "logbook").allMet)
        #expect(!PasswordRules(password: "log1", confirmation: "log1").allMet)
    }
}
