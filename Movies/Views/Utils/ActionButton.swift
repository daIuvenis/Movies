//
//  ActionButton.swift
//  Movies
//
//  Created by Anna Baidakova on 19/09/2025.
//

import SwiftUI

private enum PaddingConstant {
    static let imagePaddingTop: CGFloat = 13
    static let textPaddingBottom: CGFloat = 11
}

struct ActionButton: View {
    let iconName: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack() {
                Image(systemName: iconName)
                    .font(.title2)
                    .padding(.top, PaddingConstant.imagePaddingTop)
                    .foregroundStyle(.prussianBlue)
                
                Text(title)
                    .font(.custom("OpenSans-Regular", size: 14))
                    .foregroundStyle(.prussianBlue)
                    .padding(.bottom, PaddingConstant.textPaddingBottom)
            }
            .frame(width: 81, height: 65)
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 5)
                    .stroke(.platinum, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HStack {
        ActionButton(iconName: "heart", title: "Favorite", action: {})
        ActionButton(iconName: "bookmark", title: "Watchlist", action: {})
    }
    .padding()
    .background(Color.gray.opacity(0.1))
}
