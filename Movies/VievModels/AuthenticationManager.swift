//
//  AuthenticationManager.swift
//  Movies
//
//  Created by Anna Baidakova on 14/09/2025.
//

import Foundation

fileprivate enum AuthConstant {
    static let errorFillAllFields = "Please fill all fields with valid data"
}

@MainActor
class AuthenticationManager: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isAuthenticated = false
    
    private enum Keys {
        static let regular = "tmdb_session_id"
        static let guest = "tmdb_guest_session_id"
        static let guestExpiry = "tmdb_guest_expiry_date"
    }
    
    private let connector: TheMovieDBConnector
    private let keychain: KeychainStoring
    private let defaults: DefaultsStoring
    private let clock: DateProviding
    
    init(
        connector: TheMovieDBConnector = TheMovieDBConnector(),
        keychain: KeychainStoring = RealKeychainStore(),
        defaults: DefaultsStoring = UserDefaultsStore(),
        clock: DateProviding = SystemClock()
    ) {
        self.connector = connector
        self.keychain = keychain
        self.defaults = defaults
        self.clock = clock
    }
    
    func login(userName: String, password: String) async {
        guard !userName.isEmpty, !password.isEmpty else {
            errorMessage = AuthConstant.errorFillAllFields
            return
        }
        isLoading = true
        errorMessage = nil
        
        do {
            let requestToken = try await connector.getRequestToken(apiKey: CredentialConstant.apiKey)
            
            let isValid = try await connector.isValidCredentials(
                apiKey: CredentialConstant.apiKey,
                username: userName,
                password: password,
                requestToken: requestToken
            )
            guard isValid else {
                throw NSError(domain: "AuthError", code: 401,
                              userInfo: [NSLocalizedDescriptionKey: "Invalid credentials"])
            }
            
            let sessionId = try await connector.createSession(
                apiKey: CredentialConstant.apiKey,
                requestToken: requestToken
            )
            
            keychain.delete(key: Keys.guest)
            try saveSession(sessionId, for: Keys.regular)
            
            isAuthenticated = true
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    func loginAsGuest() async {
        isLoading = true
        errorMessage = nil
        do {
            let guestSession = try await connector.createGuestSession()
            keychain.delete(key: Keys.regular)
            try saveGuestSession(guestSession.guestSessionId, expiresAt: guestSession.expiresAt)
            isAuthenticated = true
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    func checkAuthentication() {
        if keychain.load(key: Keys.regular) != nil {
            isAuthenticated = true
            return
        }
        
        if keychain.load(key: Keys.guest) != nil,
           let expiry = defaults.string(forKey: Keys.guestExpiry),
           isGuestSessionValid(expiryDateString: expiry) {
            isAuthenticated = true
        } else {
            // або видалимо прострочену гест-сесію
            if let expiry = defaults.string(forKey: Keys.guestExpiry),
               !isGuestSessionValid(expiryDateString: expiry) {
                logout()
            }
            isAuthenticated = false
        }
    }
    
    func getSessionId() -> String? {
        if let s = keychain.load(key: Keys.regular) { return s }
        if let g = keychain.load(key: Keys.guest) { return g }
        return nil
    }
    
    func getSessionType() -> SessionType {
        if keychain.load(key: Keys.regular) != nil { return .regular }
        if keychain.load(key: Keys.guest) != nil { return .guest }
        return .none
    }
    
    func validateSession() async -> Bool {
        checkAuthentication()
        guard isAuthenticated else { return false }
        
        if let sessionId = keychain.load(key: Keys.regular) {
            do {
                let ok = try await connector.validateSession(
                    apiKey: CredentialConstant.apiKey,
                    sessionId: sessionId
                )
                if !ok { logout() }
                return ok
            } catch {
                logout()
                return false
            }
        } else if let expiry = defaults.string(forKey: Keys.guestExpiry) {
            let ok = isGuestSessionValid(expiryDateString: expiry)
            if !ok { logout() }
            return ok
        }
        return false
    }
    
    func saveSession(_ sessionId: String, for key: String) throws {
        try keychain.save(key: key, data: sessionId)
        isAuthenticated = true
    }
    
    private func saveGuestSession(_ sessionId: String, expiresAt: String) throws {
        try keychain.save(key: Keys.guest, data: sessionId)
        defaults.set(expiresAt, forKey: Keys.guestExpiry)
        isAuthenticated = true
    }
    
    private func isGuestSessionValid(expiryDateString: String) -> Bool {
        guard let expiry = GuestSessionExpiryParser.parse(expiryDateString) else { return false }
        return clock.now < expiry
    }
    
    func getGuestSessionExpiryDate() -> Date? {
        guard let s = defaults.string(forKey: Keys.guestExpiry) else { return nil }
        return GuestSessionExpiryParser.parse(s)
    }
    
    func logout() {
        keychain.delete(key: Keys.regular)
        keychain.delete(key: Keys.guest)
        defaults.removeObject(forKey: Keys.guestExpiry)
        isAuthenticated = false
    }
}

enum SessionType { case regular, guest, none }
