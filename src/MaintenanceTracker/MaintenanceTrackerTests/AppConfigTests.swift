//
//  AppConfigTests.swift
//  MaintenanceTrackerTests
//

import Foundation
import Testing
@testable import MaintenanceTracker

@MainActor
struct AppConfigTests {

    @Test func buildsHTTPSURLFromHost() {
        let url = AppConfig.url(fromHost: "abcd1234.supabase.co")
        #expect(url?.absoluteString == "https://abcd1234.supabase.co")
    }

    @Test func ignoresSurroundingSpaces() {
        let url = AppConfig.url(fromHost: "  abcd1234.supabase.co ")
        #expect(url?.absoluteString == "https://abcd1234.supabase.co")
    }

    @Test func rejectsEmptyHost() {
        #expect(AppConfig.url(fromHost: "") == nil)
    }

    @Test func rejectsFullURLInsteadOfHost() {
        // Someone pasting "https://..." into Secrets.xcconfig gets "https:" because of the // comment rule.
        #expect(AppConfig.url(fromHost: "https://abcd1234.supabase.co") == nil)
    }
}
