//
//  LaunchScreenView.swift
//  Movies
//
//  Created by Anna Baidakova on 13/09/2025.
//

import SwiftUI

struct LaunchScreenView: View {
    var body: some View {
        ZStack {
            Color(.prussianBlue)
                .ignoresSafeArea()
            
            VStack {
                Image(.logoIcon)
            }
        }
    }
}

#Preview {
    LaunchScreenView()
}
