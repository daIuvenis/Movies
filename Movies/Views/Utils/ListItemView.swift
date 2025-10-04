//
//  ListItemView.swift
//  Movies
//
//  Created by Anna Baidakova on 19/09/2025.
//

import SwiftUI

struct ListItemView: View {
    let item: ListItem
    var index: Int = 0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            AsyncImage(url: item.posterURL) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            }
            placeholder: {
                ZStack {
                    Rectangle().fill(Color.gray.opacity(0.3))
                    ProgressView()
                }
            }
            .frame(width: 120, height: 190)
            .cornerRadius(15)
            .padding(.bottom, 5)
            
            RatingCircleView(scoreProgress: item.scoreProgress)
            
            Text(item.displayName)
                .font(.custom("OpenSans-SemiBold", size: 14))
                .foregroundStyle(.marengo)
                .lineLimit(2)
                .accessibilityIdentifier("\(Accessibility.HomeViewIds.titleLabel)_\(index)")
            
        }
        .frame(width: 120)
    }
}
