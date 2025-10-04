//
//  DiscoverView.swift
//  Movies
//
//  Created by Anna Baidakova on 22/09/2025.
//

import SwiftUI

private enum PaddingConstant {
    static let defaultVerticalSpacing: CGFloat = 16
    static let minVerticalSpacing: CGFloat = 4
    static let defaultHorizontalSpacing: CGFloat = 16
}

struct DiscoverView: View {
    @StateObject private var viewModel: DiscoverViewModel
    
    init(contentType: SectionType) {
        _viewModel = StateObject(wrappedValue: DiscoverViewModel(sectionType: contentType))
    }
    
    var body: some View {
        ScrollView {
            contentList
        }
        .task {
            if viewModel.items.isEmpty {
                await viewModel.loadContent()
            }
        }
    }
    
    @ViewBuilder
    private var contentList: some View {
        LazyVStack(alignment: .leading, spacing: PaddingConstant.defaultVerticalSpacing) {
            Text(viewModel.sectionType.title)
                .font(.custom("OpenSans-SemiBold", size: 18))
                .foregroundStyle(.prussianBlue)
                .accessibilityIdentifier(Accessibility.SearchViewIds.discoverTitle)
            
            ForEach(viewModel.items) { item in
                NavigationLink(destination: DetailView(item: item)) {
                    SeeAllRowItemView(item: item)
                }
                .buttonStyle(.plain)
                .onAppear {
                    if item.id == viewModel.items.last?.id {
                        Task {
                            await viewModel.loadContent()
                        }
                    }
                }
            }
            
            if viewModel.isLoading {
                ProgressView()
            }
        }
        .padding()
    }
}

private struct SeeAllRowItemView: View {
    let item: ListItem
    
    var body: some View {
        HStack(spacing: PaddingConstant.defaultHorizontalSpacing) {
            
            imageSection
            titleSection
        }
        .frame(maxWidth: .infinity)
        .frame(height: 78)
    }
    
    @ViewBuilder
    private var imageSection: some View {
        AsyncImage(url: item.posterURL) { phase in
            if let image = phase.image {
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else {
                Rectangle().fill(Color.gray.opacity(0.3))
            }
        }
        .frame(width: 126, height: 78)
        .clipped()
        .cornerRadius(15)
    }
    
    @ViewBuilder
    private var titleSection: some View {
        VStack(alignment: .leading, spacing: PaddingConstant.minVerticalSpacing) {
            Text(item.displayName)
                .font(.custom("OpenSans-SemiBold", size: 14))
                .foregroundStyle(.prussianBlue)
                .padding(.top, -4)
            
            Text(item.overview ?? "n/d")
                .font(.custom("OpenSans-Regular", size: 14))
                .foregroundStyle(.marengo)
                .lineLimit(3)
        }
    }
}
