//
//  MoviesApp.swift
//  Movies
//
//  Created by Anna Baidakova on 13/09/2025.
//

import SwiftUI

@main
struct MoviesApp: App {
    @State private var isLaunchScreenShowing = true
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                if isLaunchScreenShowing {
                    LaunchScreenView()
                        .transition(.opacity)
                } else {
                    ContentView()
                }
            }.onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    withAnimation {
                        isLaunchScreenShowing = false
                    }
                }
            }
        }
    }
}
