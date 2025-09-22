//
//  AuthenticationManager.swift
//  Movies
//
//  Created by Anna Baidakova on 14/09/2025.
//

import Foundation

@MainActor
class AuthenticationManager: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isAuthenticated = false
    
    private let keychainKey = "tmdb_session_id"
    private let guestKeychainKey = "tmdb_guest_session_id"
    private let guestExpiryKey = "tmdb_guest_expiry_date"
    private let connector = TheMovieDBConnector()
    
    init() { }
    
    func login(userName: String, password: String) async {
        await MainActor.run {
            guard !userName.isEmpty, !password.isEmpty else {
                errorMessage = "Please fill all fields with valid data"
                return
            }
            isLoading = true
            errorMessage = nil
        }
        
        do {
            let requestToken = try await connector.getRequestToken(apiKey: Constant.apiKey)
            
            let isValid = try await connector.isValidCredentials(
                apiKey: Constant.apiKey,
                username: userName,
                password: password,
                requestToken: requestToken
            )
            
            guard isValid else {
                throw NSError(domain: "AuthError", code: 401, userInfo: [
                    NSLocalizedDescriptionKey: "Invalid credentials"
                ])
            }
            
            let sessionId = try await connector.createSession(
                apiKey: Constant.apiKey,
                requestToken: requestToken
            )
            
            KeychainManager.delete(key: guestKeychainKey)
            try await saveSession(sessionId, for: keychainKey)
            
            await MainActor.run {
                isLoading = false
                isAuthenticated = true
                errorMessage = nil
            }
            
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
    
    func loginAsGuest() async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            let guestSession = try await connector.createGuestSession()
            KeychainManager.delete(key: keychainKey)
            try await saveGuestSession(guestSession.guestSessionId, expiresAt: guestSession.expiresAt)
            
            await MainActor.run {
                isLoading = false
                isAuthenticated = true
                errorMessage = nil
            }
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
    
    @MainActor
    func checkAuthentication() {
        if KeychainManager.load(key: keychainKey) != nil {
            isAuthenticated = true
            return
        }
        
        if let guestSessionId = KeychainManager.load(key: guestKeychainKey),
           let expiryDateString = UserDefaults.standard.string(forKey: guestExpiryKey) {
            
            if isGuestSessionValid(expiryDateString: expiryDateString) {
                isAuthenticated = true
            } else {
                // Сесія протермінована - видаляємо
                logout()
                isAuthenticated = false
            }
        } else {
            isAuthenticated = false
        }
    }
    
    @MainActor
    func getSessionId() -> String? {
        // Спочатку перевіряємо regular сесію
        if let sessionId = KeychainManager.load(key: keychainKey) {
            return sessionId
        }
        // Потім guest сесію
        else if let guestSessionId = KeychainManager.load(key: guestKeychainKey) {
            return guestSessionId
        }
        return nil
    }
    
    @MainActor
    func getSessionType() -> SessionType {
        if KeychainManager.load(key: keychainKey) != nil {
            return .regular
        } else if KeychainManager.load(key: guestKeychainKey) != nil {
            return .guest
        } else {
            return .none
        }
    }
    
    @MainActor
    func validateSession() async -> Bool {
        
        checkAuthentication()
          
        guard isAuthenticated else {
            return false
        }
        
        if KeychainManager.load(key: keychainKey) != nil {
            guard let sessionId = KeychainManager.load(key: keychainKey) else {
                logout()
                return false
            }
            
            do {
                let isValid = try await connector.validateSession(
                    apiKey: Constant.apiKey,
                    sessionId: sessionId
                )
                
                if !isValid {
                    logout()
                }
                return isValid
            } catch {
                logout()
                return false
            }
        }
        else if let expiryDateString = UserDefaults.standard.string(forKey: guestExpiryKey) {
            let isValid = isGuestSessionValid(expiryDateString: expiryDateString)
            if !isValid {
                logout()
            }
            return isValid
        }
        
        return false
    }
    
    @MainActor
    func saveSession(_ sessionId: String, for keychainKey: String) throws {
        try KeychainManager.save(key: keychainKey, data: sessionId)
        isAuthenticated = true
    }
    
    @MainActor
    private func saveGuestSession(_ sessionId: String, expiresAt: String) throws {
        try KeychainManager.save(key: guestKeychainKey, data: sessionId)
        
        UserDefaults.standard.set(expiresAt, forKey: guestExpiryKey)
        
        isAuthenticated = true
    }
    
    @MainActor
    private func isGuestSessionValid(expiryDateString: String) -> Bool {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss ZZZ"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        guard let expiryDate = dateFormatter.date(from: expiryDateString) else {
            print("Error: Failed to parse the date string: \(expiryDateString)")
            return false
        }
        
        return Date() < expiryDate
    }
    
    @MainActor
    func getGuestSessionExpiryDate() -> Date? {
        guard let expiryDateString = UserDefaults.standard.string(forKey: guestExpiryKey) else {
            return nil
        }
        
        let dateFormatter = ISO8601DateFormatter()
        return dateFormatter.date(from: expiryDateString)
    }
    
    @MainActor
    func logout() {
        KeychainManager.delete(key: keychainKey)
        KeychainManager.delete(key: guestKeychainKey)
        UserDefaults.standard.removeObject(forKey: guestExpiryKey)
        isAuthenticated = false
    }
}

enum SessionType {
    case regular
    case guest
    case none
}
