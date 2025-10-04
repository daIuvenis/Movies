//
//  SearchView.swift
//  Movies
//
//  Created by Anna Baidakova on 22/09/2025.
//

import SwiftUI

private enum PaddingConstant {
    static let minVerticalSpacing: CGFloat = 4
    static let defaultHorizontalSpacing: CGFloat = 16
    static let zeroSpacing: CGFloat = 0
}

struct SearchView: View {
    
    @StateObject private var viewModel = SearchViewModel()
    
    let initialSectionType: SectionType
    
    var body: some View {
        VStack(spacing: PaddingConstant.zeroSpacing) {
            
            CustomSearchBar(
                text: $viewModel.searchQuery,
                placeholder: "Search"
            )
            
            if viewModel.searchQuery.isEmpty {
                DiscoverView(contentType: initialSectionType)
            } else {
                List {
                    if viewModel.isLoading {
                        HStack {
                            Spacer()
                            ProgressView()
                            Spacer()
                        }
                    }
                    
                    if !viewModel.movies.isEmpty {
                        Section(header: Text("Movies")
                            .font(.custom("OpenSans-SemiBold", size: 14))
                            .foregroundStyle(.prussianBlue)) {
                                ForEach(Array(viewModel.movies.enumerated()), id: \.element.id) { index, item in
                                    NavigationLink(destination: DetailView(item: item)) {
                                        SearchResultRow(item: item)
                                    }
                                    .accessibilityIdentifier("\(Accessibility.SearchViewIds.movie)_\(index)")
                                    
                                }
                            }
                    }
                    
                    if !viewModel.tvShows.isEmpty {
                        Section(header: Text("TV Shows")
                            .font(.custom("OpenSans-SemiBold", size: 14))
                            .foregroundStyle(.prussianBlue)) {
                                ForEach(Array(viewModel.tvShows.enumerated()), id: \.element.id) { index, item in
                                    NavigationLink(destination: DetailView(item: item)) {
                                        SearchResultRow(item: item)
                                    }
                                    .accessibilityIdentifier("\(Accessibility.SearchViewIds.tvShow)_\(index)")
                                }
                            }
                    }
                    
                    if !viewModel.people.isEmpty {
                        Section(header: Text("People")
                            .font(.custom("OpenSans-SemiBold", size: 14))
                            .foregroundStyle(.prussianBlue)) {
                                ForEach(Array(viewModel.people.enumerated()), id: \.element.id) { index, item in
                                    NavigationLink(destination: PersonView(id: item.id)) {
                                        SearchResultRow(item: item)
                                    }
                                    .accessibilityIdentifier("\(Accessibility.SearchViewIds.people)_\(index)")
                                }
                            }
                    }
                }
                .listStyle(.plain)
            }
        }
    }
}

private struct SearchResultRow: View {
    let item: ListItem
    
    var body: some View {
        HStack(spacing: PaddingConstant.defaultHorizontalSpacing) {
            AsyncImage(url: item.posterURL ?? item.profileURL) { phase in
                if let image = phase.image {
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    ZStack {
                        Rectangle().fill(Color.gray.opacity(0.3))
                        Image(systemName: item.displayMediaType == "person" ? "person.fill" : "film.fill")
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .foregroundColor(.white)
                    }
                }
            }
            .frame(width: 32, height: 48)
            .cornerRadius(8)
            
            VStack(alignment: .leading) {
                Text(item.displayName)
                    .font(.custom("OpenSans-SemiBold", size: 14))
                    .foregroundStyle(.prussianBlue)
                    .lineLimit(2)
                    .accessibilityIdentifier(Accessibility.SearchViewIds.itemTitleLabel)
                
                if item.displayMediaType == "person" {
                    Text("\(item.knownForDepartment ?? "n/d") •  \(item.knownFor?.first?.displayName ?? "n/d")")
                        .font(.custom("OpenSans-Regular", size: 14))
                        .foregroundColor(.marengo)
                }
            }
        }
        .padding(.vertical, PaddingConstant.minVerticalSpacing)
    }
}
