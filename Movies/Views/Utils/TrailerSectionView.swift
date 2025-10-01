//
//  TrailerSectionView.swift
//  Movies
//
//  Created by Anna Baidakova on 23/09/2025.
//

import SwiftUI

struct TrailerSectionView<Content: View>: View {
    let trailers: [Video]
    let title: String
    @ViewBuilder let content: Content
    
    init(
        trailers: [Video],
        title: String,
        @ViewBuilder content: () -> Content
    ) {
        self.trailers = trailers
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: title)
            
            content
            
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 12) {
                    ForEach(trailers) { trailer in
                        if let url = trailer.youtubeURL {
                            Link(destination: url) {
                                TrailerItemView(trailer: trailer)
                            }
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}
