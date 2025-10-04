//
//  DetailsView.swift
//  Movies
//
//  Created by Anna Baidakova on 17/09/2025.
//

import SwiftUI

private enum PaddingConstant {
    static let defaultVerticalSpacing: CGFloat = 16
    static let minVerticalSpacing: CGFloat = 4
    static let lazyHStackSpacing: CGFloat = 15
    static let defaultHorizontalSpacing: CGFloat = 16
    static let minHorizontalSpacing: CGFloat = 8
}

struct DetailView: View {
    let item: ListItem
    
    @StateObject private var viewModel: DetailViewModel
    
    init(item: ListItem) {
        self.item = item
        _viewModel = StateObject(wrappedValue: DetailViewModel(item: item))
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                titleSection
                contentRatingSection
                HStack {
                    trailerSection
                }
                categoriesSection
                    .padding(.horizontal, PaddingConstant.defaultHorizontalSpacing)
                descriptionSection
                actionButtonsSection
                    .padding(.horizontal, PaddingConstant.defaultHorizontalSpacing)
                castsSection
                
                if let seasons = viewModel.tvEpisodDetail?.seasons, !seasons.isEmpty {
                    currentSeasonSection
                }
                
                socialSection
                
                mediaSection
                
                recomendationsSection
            }
            .padding()
        }
        .navigationTitle(item.displayName)
        .navigationBarTitleDisplayMode(.inline)
        
        .task {
            await viewModel.fetchAllDetails()
        }
        
    }
    
    //TODO: builders
    @ViewBuilder
    private var titleSection: some View {
        HStack(spacing: 4) {
            Text(item.displayName)
                .font(.custom("OpenSans-Medium", size: 18))
                .lineLimit(2)
                .foregroundStyle(.black)
                .accessibilityIdentifier(Accessibility.DetailViewIds.titleLabel)
            
            Text("(\(item.yearText))")
                .font(.custom("OpenSans-Light", size: 14))
                .foregroundStyle(.black)
            
            Spacer()
        }
        .padding(.horizontal, 16)
    }
    
    @ViewBuilder
    private var contentRatingSection: some View {
        HStack(spacing: 27) {
            Text(viewModel.contentRating ?? "0")
                .font(.custom("OpenSans-Light", size: 14))
                .foregroundStyle(.black)
            
            RatingCircleView(scoreProgress: item.scoreProgress)
            
            Spacer()
            
            Text("\(viewModel.runtimeText ?? "0")")
                .font(.custom("OpenSans-Regular", size: 14))
                .foregroundStyle(.graniteGray)
        }
        .padding(.horizontal, PaddingConstant.defaultHorizontalSpacing)
    }
    
    @ViewBuilder
    private var trailerSection: some View {
        if viewModel.isLoading {
            ProgressView()
                .frame(height: 230)
                .frame(maxWidth: .infinity)
        } else if let trailer = viewModel.trailer, let url = trailer.youtubeURL {
            Link(destination: url) {
                ZStack {
                    
                    AsyncImage(url: trailer.youtubeThumbnailURL) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        ZStack {
                            Rectangle().fill(Color.gray.opacity(0.3))
                            ProgressView()
                        }
                    }
                    
                    Image(systemName: "play.circle")
                        .font(.system(size: 35))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.turquoiseGreen, .blueGreen],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    
                    
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 230)
            .clipped()
        } else if let errorMessage = viewModel.errorMessage {
            Text(errorMessage)
                .foregroundColor(.red)
        }
    }
    
    @ViewBuilder
    private var categoriesSection: some View {
        if let categories = viewModel.categories, !categories.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: PaddingConstant.minHorizontalSpacing) {
                    ForEach(categories, id: \.self) { categoryName in
                        Text(categoryName)
                            .font(.custom("OpenSans-Regular", size: 14))
                            .foregroundStyle(.marengo)
                            .padding(.horizontal, PaddingConstant.minHorizontalSpacing)
                            .padding(.vertical, 7)
                            .overlay(
                                RoundedRectangle(cornerRadius: 5)
                                    .stroke(.platinum, lineWidth: 1)
                            )
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    private var descriptionSection: some View {
        Text(viewModel.item.overview!)
            .font(.custom("OpenSans-Regular", size: 14))
            .foregroundStyle(.marengo)
            .padding(.horizontal)
    }
    
    @ViewBuilder
    private var actionButtonsSection: some View {
        HStack {
            ForEach(DetailActionType.allCases) { actionType in
                
                ActionButton(
                    iconName: actionType.iconName,
                    title: actionType.title,
                    action: {print("Tapped My Lists")
                    })
            }
        }
    }
    
    @ViewBuilder
    private var castsSection: some View {
        
        SectionTitle(title: "Series Cast")
        
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(alignment: .top, spacing: PaddingConstant.lazyHStackSpacing) {
                ForEach(viewModel.cast, id: \.id) { member in
                    ActorView(actor: member)
                }
            }
            .padding(.horizontal)
        }
        .accessibilityIdentifier(Accessibility.DetailViewIds.seriesCastsScrollView)
    }
    
    @ViewBuilder
    private var currentSeasonSection: some View {
        SectionTitle(title: "Current Season")
        
        if let seasons = viewModel.tvEpisodDetail?.seasons {
            VStack() {
                ForEach(seasons) { season in
                    SeasonView(season: season, imageURL: viewModel.tvEpisodDetail?.posterURL)
                }
            }
            .padding(.horizontal, PaddingConstant.defaultHorizontalSpacing)
        }
    }
    
    @ViewBuilder
    private var socialSection: some View {
        VStack {
            ZStack {
                SectionTitle(title: "Social")
                
                UnderlinedTabView(
                    selectedTab: $viewModel.selectedDiscussionTab,
                    reviewCount: viewModel.reviewCount,
                    discussionCount: viewModel.reviewCount
                )
                .padding(.top, 12)
            }
            
            if viewModel.selectedDiscussionTab == .reviews {
                if viewModel.reviews.isEmpty {
                    Text("There are no reviews for \(viewModel.item.displayName). Login to be first!")
                        .font(.custom("OpenSans-Regular", size: 14))
                        .foregroundColor(.black)
                        .padding()
                } else {
                    ForEach(viewModel.reviews) { review in
                        ReviewItemView(review: review)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            } else {
                Text("There are no discussions for \(viewModel.item.displayName). Login to be first!")
                    .font(.custom("OpenSans-Regular", size: 14))
                    .foregroundColor(.black)
                    .padding()
            }
        }
    }
    
    @ViewBuilder
    private var mediaSection: some View {
        VStack {
            HStack {
                Text("Media")
                    .font(.custom("OpenSans-SemiBold", size: 18))
                    .foregroundStyle(.prussianBlue)
                
                MediaTabView(
                    selectedTab: $viewModel.selectedMediaTab,
                    videoCount: viewModel.videos.count,
                    backdropCount: viewModel.backdrops.count
                )
            }
            .padding(.horizontal, PaddingConstant.defaultHorizontalSpacing)
            
            switch viewModel.selectedMediaTab {
            case .popular:

                trailerSection
                
            case .videos:
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack {
                        ForEach(viewModel.videos) { video in
                            TrailerItemView(trailer: video)
                        }
                    }
                    .padding(.horizontal)
                    .frame(height: 180)
                }
                
            case .backdrops:
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack {
                        ForEach(viewModel.backdrops) { backdrop in
                            AsyncImage(url: backdrop.imageURL) { $0.resizable()
                                .aspectRatio(contentMode: .fit) }
                            placeholder: {
                                ProgressView()
                            }
                            .frame(height: 180)
                            .cornerRadius(8)
                        }
                    }.padding(.horizontal)
                }
            }
            
            Divider()
                .padding(.top, 25)
        }
    }
    
    @ViewBuilder
    private var recomendationsSection: some View {
        Text("Recomendations")
            .font(.custom("OpenSans-SemiBold", size: 18))
            .foregroundStyle(.prussianBlue)
            .padding(.horizontal, PaddingConstant.defaultHorizontalSpacing)
        
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(alignment: .top, spacing: 12) {
                ForEach(viewModel.recommendationsResults, id: \.id) { item in
                    NavigationLink(destination: DetailView(item: item)) {
                        ListItemView(item: item)
                    }
                }
            }
            .padding(.horizontal)
        }
    }
    
}

private struct ActorView: View {
    var actor: CastMember!
    
    var body: some View {
        NavigationLink(destination: PersonView(id: actor.id)) {
            VStack(spacing: PaddingConstant.minVerticalSpacing) {
                AsyncImage(url: actor.profileURL) { image in
                    image.image?
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                }
                .frame(height: 113)
                
                Text(actor.name)
                    .font(.custom("OpenSans-Regular", size: 11))
                    .foregroundStyle(.prussianBlue)
                    .padding(.top, 4)
                
                Text(actor.character ?? "-")
                    .font(.custom("OpenSans-Regular", size: 10))
                    .foregroundStyle(.graniteGray)
                    .padding(.top, -2)
            }
            .frame(width: 82)
            
        }
    }
}

private struct SeasonView: View {
    var season: Season!
    var imageURL: URL!
    
    var body: some View {
        VStack {
            HStack {
                AsyncImage(url: imageURL) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 32, height: 48)
                        .clipped()
                } placeholder: {
                    ProgressView()
                        .frame(width: 300, height: 150)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(season.name)
                        .font(.custom("OpenSans-SemiBold", size: 14))
                        .foregroundStyle(.black)
                    
                    Text("\(season.yearText) | \(season.episodCount) Episodes")
                        .font(.custom("OpenSans-Regular", size: 14))
                        .foregroundStyle(.marengo)
                }
                .padding(.leading, PaddingConstant.defaultHorizontalSpacing)
                
                Spacer()
            }
            Divider()
        }
    }
}

private struct UnderlinedTabView: View {
    @Binding var selectedTab: DiscussionTab
    let reviewCount: Int
    let discussionCount: Int
    
    @Namespace private var namespace
    
    var body: some View {
        HStack {
            ForEach(DiscussionTab.allCases, id: \.self) { tab in
                Button(action: {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                        selectedTab = tab
                    }
                }) {
                    VStack(spacing: PaddingConstant.minHorizontalSpacing) {
                        let count = (tab == .reviews) ? reviewCount : discussionCount
                        Text("\(tab.rawValue) (\(count))")
                            .font(.custom("OpenSans-Regular", size: 14))
                            .foregroundColor(.marengo)
                        
                        if selectedTab == tab {
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [.turquoiseGreen, .blueGreen],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(height: 3)
                                .matchedGeometryEffect(id: "underline", in: namespace)
                        } else {
                            Capsule().fill(Color.clear).frame(height: 3)
                        }
                    }
                    .frame(width: 100)
                }
            }
        }
    }
}

private struct ReviewItemView: View {
    let review: Review
    
    var body: some View {
        VStack(alignment: .leading, spacing: PaddingConstant.minHorizontalSpacing) {
            Text("A review by \(review.author)")
                .font(.custom("OpenSans-Bold", size: 14))
                .foregroundStyle(.black)
            Text(review.content)
                .font(.custom("OpenSans-Light", size: 12))
                .foregroundColor(.graniteGray)
        }
        .padding()
    }
}

private struct MediaTabView: View {
    @Binding var selectedTab: MediaTab
    let videoCount: Int
    let backdropCount: Int
    
    @Namespace private var namespace
    
    var body: some View {
        HStack {
            ForEach(MediaTab.allCases, id: \.self) { tab in
                Button(action: {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                        selectedTab = tab
                    }
                }) {
                    VStack(spacing: 3) {
                        let countText = getCountText(for: tab)
                        Text(tab.rawValue + countText)
                            .font(.custom("OpenSans-Regular", size: 14))
                            .foregroundColor(.marengo)
                            .lineLimit(1)
                            .padding(.top, 8)
                        
                        if selectedTab == tab {
                            Capsule()
                                .fill(LinearGradient(
                                    colors: [.turquoiseGreen, .blueGreen],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ))
                                .frame(height: 3)
                                .matchedGeometryEffect(id: "mediaUnderline", in: namespace)
                        } else {
                            Capsule().fill(Color.clear).frame(height: 3)
                        }
                    }
                }
            }
        }
    }
    
    private func getCountText(for tab: MediaTab) -> String {
        switch tab {
        case .videos: return " (\(videoCount))"
        case .backdrops: return " (\(backdropCount))"
        default: return ""
        }
    }
}

private struct SectionTitle: View {
    let title: String

    init(title: String) {
        self.title = title
    }

    var body: some View {
        HStack {
            Text(title)
                .font(.custom("OpenSans-SemiBold", size: 18))
                .foregroundStyle(.prussianBlue)

            Spacer()
        }
        .padding([.horizontal, .top])
    }
}

enum DetailActionType: CaseIterable, Identifiable {
    case myLists
    case favorite
    case watchlist
    case rate
    
    var id: Self { self }
    
    var title: String {
        switch self {
        case .myLists:
            return "My Lists"
        case .favorite:
            return "Favorite"
        case .watchlist:
            return "Watchlist"
        case .rate:
            return "Rate"
        }
    }
    
    var iconName: String {
        switch self {
        case .myLists:
            return "list.bullet"
        case .favorite:
            return "heart"
        case .watchlist:
            return "bookmark"
        case .rate:
            return "star"
        }
    }
}

#Preview {
    let mockViewModel = DetailViewModel.mock
    
    return NavigationView {
        DetailView(item: mockViewModel.item)
    }
}
