//
//  HomeView.swift
//  Movies
//
//  Created by Anna Baidakova on 14/09/2025.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var authManager: AuthenticationManager
    
    @StateObject private var viewModel: HomeViewModel = HomeViewModel()
    
    var body: some View {
        ZStack {
            backgroundScene
            backgroundGradient
            ScrollView(.vertical, showsIndicators: false) {
                
                VStack(spacing: 24) {
                    whatIsPopularSection
                    freeToWatchSection
                    trailersSection
                    trendingSection
                    
                    Spacer()
                        .frame(height: 70)
                }
                .padding(.top, 115)
            }
        }
        .ignoresSafeArea()
        .task {
            await viewModel.loadAllContent()
        }
    }
    
    @ViewBuilder
    private var backgroundScene: some View {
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
private struct TrailerSectionView<Content: View>: View {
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
    
private struct HorizontalSectionView<Content: View, Destination: View>: View {
    let title: String
    let items: [ListItem]
    let seeAllDestination: () -> Destination
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: title, destination: seeAllDestination)
            content
            
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: 12) {
                    ForEach(items, id: \.id) { item in
                        NavigationLink(destination: DetailView(item: item)) {
                            ListItemView(item: item)
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

private struct SectionHeader<Destination: View>: View {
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
