//
//  SectionHeaderView.swift
//  Movies
//
//  Created by Anna Baidakova on 23/09/2025.
//

import SwiftUI

struct SectionHeader<Destination: View>: View {
    let title: String
    let destination: (() -> Destination)?
    
    init(title: String) where Destination == EmptyView {
        self.title = title
        self.destination = nil
    }
    
    init(title: String, @ViewBuilder destination: @escaping () -> Destination) {
        self.title = title
        self.destination = destination
    }
    
    var body: some View {
        HStack {
            Text(title)
                .font(.custom("OpenSans-SemiBold", size: 18))
                .foregroundStyle(.black)
            
            Spacer()
            
            if let destination = destination {
                NavigationLink(destination: destination) {
                    Text("See All")
                        .font(.custom("OpenSans-SemiBold", size: 14))
                        .foregroundStyle(.brihtCerulean)
                }
            }
        }
        .padding([.horizontal, .top])
    }
}
