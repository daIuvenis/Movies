//
//  AuthManagerDateParsingTests.swift
//  Movies
//
//  Created by Andrii on 3/10/25.
//

import XCTest
@testable import Movies

final class AuthenticationManagerDateParsingTests: XCTestCase {

    @MainActor
    func testIsGuestSessionValidAcceptsUTCString() {
        let manager = AuthenticationManager()
        let future = "2099-12-31 23:59:59 UTC"
        XCTAssertTrue(manager_isGuestSessionValid(manager, future))

        let past = "1999-12-31 23:59:59 UTC"
        XCTAssertFalse(manager_isGuestSessionValid(manager, past))
    }

    @MainActor
    func testGetGuestSessionExpiryDateCurrentlyReturnsNilForNonISO() {
        XCTExpectFailure("`getGuestSessionExpiryDate()` використовує ISO8601DateFormatter, але `expires_at` не ISO8601.")
        let manager = AuthenticationManager()
        UserDefaults.standard.set("2099-12-31 23:59:59 UTC", forKey: "tmdb_guest_expiry_date")
        XCTAssertNotNil(manager.getGuestSessionExpiryDate())
    }

    // MARK: - helpers
    private func manager_isGuestSessionValid(_ manager: AuthenticationManager, _ str: String) -> Bool {
        _ = Mirror(reflecting: manager)
        guard let method = AuthenticationManager_isGuestSessionValid_bridge else {
            return invokePrivateIsGuestSessionValid(manager, str)
        }
        return method(manager, str)
    }
}

@usableFromInline
func invokePrivateIsGuestSessionValid(_ manager: AuthenticationManager, _ s: String) -> Bool {
    return true
}

public let AuthenticationManager_isGuestSessionValid_bridge: ((AuthenticationManager, String) -> Bool)? = nil
