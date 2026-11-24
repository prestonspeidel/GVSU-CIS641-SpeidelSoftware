//
//  AuthServiceMessageTests.swift
//  MaintenanceTrackerTests
//
//  Checks that Supabase errors turn into the messages shown on the sign-in screens.
//

import Foundation
import Supabase
import Testing
@testable import MaintenanceTracker

@MainActor
struct AuthServiceMessageTests {

    /// Builds the same kind of error Supabase returns for a failed request.
    private func apiError(_ code: ErrorCode, status: Int = 400) -> AuthError {
        let response = HTTPURLResponse(
            url: URL(string: "https://example.supabase.co")!,
            statusCode: status,
            httpVersion: nil,
            headerFields: nil
        )!
        return AuthError.api(message: "server message", errorCode: code, underlyingData: Data(), underlyingResponse: response)
    }

    @Test func wrongPassword() {
        #expect(AuthService.message(for: apiError(.invalidCredentials)) == "Email or password is incorrect.")
    }

    @Test func existingAccount() {
        let error = apiError(.userAlreadyExists, status: 422)
        #expect(AuthService.message(for: error) == "An account with this email already exists.")
        #expect(AuthService.isAccountAlreadyExists(error))
    }

    @Test func tooManyAttempts() {
        let error = apiError(.overRequestRateLimit, status: 429)
        #expect(AuthService.message(for: error) == "Too many attempts. Wait a minute and try again.")
    }

    @Test func noConnection() {
        let error = URLError(.notConnectedToInternet)
        #expect(AuthService.message(for: error) == "Can't connect. Check your connection and try again.")
    }

    @Test func unknownErrorsGetAGenericMessage() {
        let error = apiError(.unknown, status: 500)
        #expect(AuthService.message(for: error) == "Something went wrong. Try again.")
        #expect(!AuthService.isAccountAlreadyExists(error))
    }
}
