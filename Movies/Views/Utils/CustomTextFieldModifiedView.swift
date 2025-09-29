//
//  CustomTextFieldModifiedView.swift
//  Movies
//
//  Created by Andrii on 28/9/25.
//

import SwiftUI

struct CustomTextFieldModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .font(.custom("OpenSans-Regular", size: 20))
            .foregroundStyle(.black)
            .frame(height: 52)
            .padding(.horizontal, 12)
            .background(.lightGray)
            .cornerRadius(5)
            .overlay(
                RoundedRectangle(cornerRadius: 5)
                    .stroke(Color.white, lineWidth: 1)
            )
            .textFieldStyle(PlainTextFieldStyle())
    }
}
