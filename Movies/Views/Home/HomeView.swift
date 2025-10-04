//
//  HomeView.swift
//  Movies
//
//  Created by Anna Baidakova on 14/09/2025.
//

import SwiftUI

private enum PaddingConstant {
    static let defaultVerticalSpacing: CGFloat = 16
    static let verticalSpacing: CGFloat = 24
    static let verticalStackViewSpacingTop: CGFloat = 115
    static let verticalStackViewSpacingBottom: CGFloat = 90
    static let lazyHSpacing: CGFloat = 12
}

struct HomeView: View {
    @EnvironmentObject private var authManager: AuthenticationManager
    
    @StateObject private var viewModel: HomeViewModel = HomeViewModel()
    
    var body: some View {
        ZStack {
            backgroundImage
            backgroundGradient
            ScrollView(.vertical, showsIndicators: false) {
                
                VStack(spacing: PaddingConstant.verticalSpacing) {
                    whatIsPopularSection
                    freeToWatchSection
                    trailersSection
                    trendingSection
                }
                .padding(.top, PaddingConstant.verticalStackViewSpacingTop)
                .padding(.bottom, PaddingConstant.verticalStackViewSpacingBottom)
            }
        }
        .ignoresSafeArea()
        .task {
            await viewModel.loadAllContent()
        }
    }
    
    @ViewBuilder
    private var backgroundImage: some View {
        BackgroundImage()
            .offset(x: -50, y: -150)
            .opacity(0.5)
            .clipped()
    }
    
    private var trailersSection: some View {
        TrailerSectionView(
            trailers: viewModel.trailersForSelectedType,
            title: "Latest Trailers"
        ) {
            CustomSegmentedPicker(
                selectedType: $viewModel.selectedTrailerType,
                types: PopularContentType.allCases
            )
        }
    }
    
    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color(.vividSkyBlue).opacity(0.3),
                .white,
                .white
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }
    
    private var whatIsPopularSection: some View {
        HorizontalSectionView(
            title: viewModel.selectedPopularSection.title,
            items: viewModel.itemsForSelectedPopularType,
            seeAllDestination: {
                SearchView(initialSectionType: viewModel.selectedPopularSection)
            }
        ) {
            let pickerBinding = Binding<PopularContentType>(
                get: {
                    if case .popular(let type) = viewModel.selectedPopularSection { return type }
                    return .streaming
                },
                set: { newType in
                    viewModel.selectedPopularSection = .popular(type: newType)
                }
            )
            CustomSegmentedPicker(
                selectedType: pickerBinding,
                types: PopularContentType.allCases
            )
        }
        .accessibilityIdentifier(Accessibility.HomeViewIds.popularList)
    }
    
    private var freeToWatchSection: some View {
        HorizontalSectionView(
            title: viewModel.selectedFreeSection.title,
            items: viewModel.itemsForSelectedFreeType,
            seeAllDestination: {
                SearchView(initialSectionType: viewModel.selectedFreeSection)
            }
        ) {
            let pickerBinding = Binding<FreeToWatchType>(
                get: {
                    if case .freeToWatch(let type) = viewModel.selectedFreeSection { return type }
                    return .movies
                },
                set: { newType in
                    viewModel.selectedFreeSection = .freeToWatch(type: newType)
                }
            )
            CustomSegmentedPicker(
                selectedType: pickerBinding,
                types: FreeToWatchType.allCases
            )
        }
    }
    
    private var trendingSection: some View {
        HorizontalSectionView(
            title: viewModel.selectedTrendingSection.title,
            items: viewModel.itemsForSelectedTrendingType,
            seeAllDestination: {
                SearchView(initialSectionType: viewModel.selectedTrendingSection)
            }
        ) {
            let pickerBinding = Binding<TrendingType>(
                get: {
                    if case .trending(let type) = viewModel.selectedTrendingSection { return type }
                    return .today
                },
                set: { newType in
                    viewModel.selectedTrendingSection = .trending(type: newType)
                }
            )
            CustomSegmentedPicker(
                selectedType: pickerBinding,
                types: TrendingType.allCases
            )
        }
    }
}

//TODO: private structs
private struct HorizontalSectionView<Content: View, Destination: View>: View {
    let title: String
    let items: [ListItem]
    let seeAllDestination: () -> Destination
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: PaddingConstant.defaultVerticalSpacing) {
            SectionHeader(title: title, destination: seeAllDestination)
            content
            
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: PaddingConstant.lazyHSpacing) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                        NavigationLink(destination: DetailView(item: item)) {
                            ListItemView(item: item, index: index)
                        }
                        .accessibilityIdentifier("\(Accessibility.HomeViewIds.movie)_\(index)")
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

//TODO: Enum
enum HeaderTitle {
    case popular
    case freeToWatch
    case trailers
    case trending
    case custom(String)
    
    var rawValue: String {
        switch self {
        case .popular: return "What's Popular"
        case .freeToWatch: return "Free To Watch"
        case .trailers: return "Latest Trailers"
        case .trending: return "Trending"
        case .custom(let title): return title
        }
    }
}

#Preview {
    HomeView()
}
