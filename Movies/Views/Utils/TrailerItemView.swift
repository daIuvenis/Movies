//
//  TrailerItemView.swift
//  Movies
//
//  Created by Anna Baidakova on 19/09/2025.
//

import SwiftUI

struct TrailerItemView: View {
    let trailer: Video
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                AsyncImage(url: trailer.youtubeThumbnailURL) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 280, height: 150)
                } placeholder: {
                    ZStack {
                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                        ProgressView()
                    }
                }
                VStack {
                    HStack {
                        Image(systemName: "play.circle")
                            .font(.system(size: 35))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.turquoiseGreen, .blueGreen],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                        Spacer()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                .padding(16)
                
            }
            .cornerRadius(15)
            
            Text(trailer.name)
                .font(.custom("OpenSans-SemiBold", size: 14))
                .foregroundColor(.black)
                .lineLimit(1)
                .frame(alignment: .leading)
            
        }
        .frame(width: 280)
    }
}
