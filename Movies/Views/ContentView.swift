//
//  ContentView.swift
//  Movies
//
//  Created by Anna Baidakova on 13/09/2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var authManager = AuthenticationManager()
    @State private var showingSessionAlert = false
    
    @State private var isCheckingAuth = true
    
    var body: some View {
        Group {
            if isCheckingAuth {
                ProgressView()
            } else if authManager.isAuthenticated {
                MainView()
                    .environmentObject(authManager)
            } else {
                LoginView()
                    .environmentObject(authManager)
            }
        }
        .task {
            await checkSessionAtStartup()
        }
        .alert("Session Expired", isPresented: $showingSessionAlert) {
            Button("OK") {
                authManager.logout()
            }
        } message: {
            Text("Your guest session has expired. Please log in again.")
        }
    }
    
    private func checkSessionAtStartup() async {
        let isValid = await authManager.validateSession()
        
        if !isValid && authManager.getSessionType() != .none {
            showingSessionAlert = true
        }
        
        isCheckingAuth = false
    }
}

#Preview {
    ContentView()
}
