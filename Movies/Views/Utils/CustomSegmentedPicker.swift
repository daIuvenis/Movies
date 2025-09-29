//
//  CustomSegmentedPicker.swift
//  Movies
//
//  Created by Anna Baidakova on 15/09/2025.
//

import SwiftUI

protocol PickerItem: RawRepresentable, CaseIterable, Hashable where RawValue == String {}
extension PopularContentType: PickerItem {}
extension FreeToWatchType: PickerItem {}
extension TrendingType: PickerItem {}

private enum PaddingConstant {
    static let textVerticalPadding: CGFloat = 12
}

struct CustomSegmentedPicker<T: PickerItem>: View {
    @Binding var selectedType: T
    let types: [T]
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(types, id: \.self) { type in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedType = type
                    }
                }) {
                    Text(type.rawValue)
                        .font(
                            .custom(selectedType == type ? "OpenSans-SemiBold" : "OpenSans-Regular", size: 14)
                        )
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, PaddingConstant.textVerticalPadding)
                        .cornerRadius(25)
                        .background(
                            backgroundForType(type)
                        )
                        .mask(
                            RoundedRectangle(cornerRadius: 25)
                        )
                }
            }
        }
        .background(.white)
        .overlay(
            RoundedRectangle(cornerRadius: 25)
                .stroke(Color.vividSkyBlue, lineWidth: 1)
        )
        .cornerRadius(25)
        .padding(.horizontal)
        
    }
    
    @ViewBuilder
    private func backgroundForType(_ type: T) -> some View {
        if selectedType == type {
            LinearGradient(
                colors: [.turquoiseGreen, .blueGreen],
                startPoint: .leading,
                endPoint: .trailing
            )
        } else {
            Color(.white)
        }
    }
}

#Preview {
    CustomSegmentedPicker(
        selectedType: .constant(.streaming),
        types: PopularContentType.allCases
    )
}
