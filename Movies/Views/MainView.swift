//
//  MainView.swift
//  Movies
//
//  Created by Anna Baidakova on 17/09/2025.
//

import SwiftUI

struct MainView: View {
    @EnvironmentObject private var authManager: AuthenticationManager
    
    init() {
        UITextField.appearance(whenContainedInInstancesOf: [UISearchBar.self]).textColor = .red
    }
    
    var body: some View {
        TabView {
            NavigationView {
                HomeView()
                    .navigationTitle("")
                    .navigationBarTitleDisplayMode(.inline)
                    .accessibilityIdentifier(Accessibility.TabBarIds.homeTab)
            }
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }
            
            NavigationView {
                SearchView(initialSectionType: SectionType.popular(type: .onTV))
                    .navigationTitle("")
                    .navigationBarTitleDisplayMode(.inline)
            }
            .tabItem {
                Label("Search", systemImage: "magnifyingglass")
                    .accessibilityIdentifier(Accessibility.TabBarIds.searchTab)
            }
            
            NavigationView {
                Text("Create")
            }
            .accessibilityIdentifier(Accessibility.TabBarIds.createTab)
            .tabItem {
                Label("Create", systemImage: "plus")
            }
            
            NavigationView {
                VStack {
                    Text("Profile Screen")
                    Button("Logout") {
                        authManager.logout()
                    }
                    .accessibilityIdentifier(Accessibility.ProfileViewIds.logoutButton)
                    .padding()
                }
            }
            .accessibilityIdentifier(Accessibility.TabBarIds.profileTab)
            .tabItem {
                Label("Profile", systemImage: "person.fill")
            }
        }
        .tint(.brihtCerulean)
        .foregroundStyle(.lightGray)
    }
}
