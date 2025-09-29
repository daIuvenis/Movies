//
//  BackgroundView.swift
//  Movies
//
//  Created by Anna Baidakova on 23/09/2025.
//
import SwiftUI

struct BackgroundImage: View {
    var body: some View {
        Image(.background)
            .resizable()
            .scaledToFill()
            .frame(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height + 30)
            .edgesIgnoringSafeArea(.all)
    }
}
