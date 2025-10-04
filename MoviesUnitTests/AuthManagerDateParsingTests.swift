//
//  AuthManagerDateParsingTests.swift
//  Movies
//
//  Created by Andrii on 3/10/25.
//

import XCTest
@testable import Movies

@MainActor
final class AuthenticationManagerDateParsingTests: XCTestCase {
    
    func testGuestValidSetsAuthenticatedTrueAndReturnsGuestId() {
        let keychain = MockKeychain(guestId: "guest_123")
        let defaults = InMemoryDefaults()
        defaults.set("2099-12-31 23:59:59 UTC", forKey: "tmdb_guest_expiry_date")
        
        let manager = AuthenticationManager(
            connector: TheMovieDBConnector(),
            keychain: keychain,
            defaults: defaults,
            clock: FixedClock(now: ISO8601DateFormatter().date(from: "2025-01-01T00:00:00Z")!)
        )
        
        manager.checkAuthentication()
        XCTAssertTrue(manager.isAuthenticated)
        XCTAssertEqual(manager.getSessionId(), "guest_123")
        XCTAssertEqual(manager.getSessionType(), .guest)
    }
    
    func testGuestExpiredLogsOutAndIsAuthenticatedFalse() {
        let keychain = MockKeychain(guestId: "guest_123")
        let defaults = InMemoryDefaults()
        defaults.set("2000-01-01 00:00:00 UTC", forKey: "tmdb_guest_expiry_date")
        
        let manager = AuthenticationManager(
            keychain: keychain,
            defaults: defaults,
            clock: FixedClock(now: ISO8601DateFormatter().date(from: "2025-01-01T00:00:00Z")!)
        )
        
        manager.checkAuthentication()
        XCTAssertFalse(manager.isAuthenticated)
        XCTAssertNil(manager.getSessionId())
        XCTAssertEqual(manager.getSessionType(), .none)
    }
}

struct FixedClock: DateProviding { let now: Date }

final class InMemoryDefaults: DefaultsStoring {
    private var store: [String: Any] = [:]
    func string(forKey: String) -> String? { store[forKey] as? String }
    func set(_ value: Any?, forKey: String) { store[forKey] = value }
    func removeObject(forKey: String) { store.removeValue(forKey: forKey) }
}

final class MockKeychain: KeychainStoring {
    private var store: [String: String] = [:]

    init(regularId: String? = nil, guestId: String? = nil) {
        if let r = regularId { store["tmdb_session_id"] = r }
        if let g = guestId  { store["tmdb_guest_session_id"] = g }
    }

    func save(key: String, data: String) throws {
        store[key] = data
    }

    func load(key: String) -> String? {
        store[key]
    }

    func delete(key: String) {
        store.removeValue(forKey: key)
    }
}
