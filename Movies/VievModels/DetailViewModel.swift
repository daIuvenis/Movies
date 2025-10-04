//
//  DetailViewModel.swift
//  Movies
//
//  Created by Anna Baidakova on 17/09/2025.
//

import Foundation

@MainActor
class DetailViewModel: ObservableObject {
    @Published var trailer: Video?
    
    @Published var movieEpisodDetail: MovieEpisodDetailResponse?
    @Published var categories: [String]?
    
    @Published var tvEpisodDetail: TVEpisodDetailResponse?
    @Published var cast: [CastMember] = []
    
    @Published var contentRating: String?
    
    @Published var reviews: [Review] = []
    @Published var reviewCount: Int = 0
    @Published var selectedDiscussionTab: DiscussionTab = .discussions
    
    @Published var videos: [Video] = []
    @Published var mostPopularVideos: Video?
    @Published var backdrops: [ImageInfo] = []
    @Published var posters: [ImageInfo] = []
    @Published var selectedMediaTab: MediaTab = .popular
    
    @Published var recommendationsResults: [ListItem] = []
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    let item: ListItem
    private let connector = TheMovieDBConnector()
    
    init(item: ListItem) {
        self.item = item
    }
    
    var runtimeText: String? {
        if let movieRuntime = movieEpisodDetail?.runtime {
            return "\(movieRuntime)m"
        }
        if let tvRuntime = tvEpisodDetail?.lastEpisodeToAir?.runtime {
            return "\(tvRuntime)m"
        }
        return nil
    }
    
    func fetchAllDetails() async {
        isLoading = true
        errorMessage = nil
        
        do {
            async let ratingTask = fetchContentRating()
            async let castTask = fetchCast()
            async let reviewsTask = fetchReviews()
            async let imagesTask = fetchImages()
            async let videosTask = fetchVideos()
            async let tvRecommendationsTask = fetchRecommendations()
                        
            let mediaType = item.inferredMediaType
            
            if mediaType.rawValue == MediaType.movie.rawValue {
                self.movieEpisodDetail = try await connector.fetchMovieEpisodDetail(apiKey: CredentialConstant.apiKey, id: item.id)
                self.categories = movieEpisodDetail?.genres.map { $0.name }
            } else if mediaType.rawValue == MediaType.tv.rawValue {
                self.tvEpisodDetail = try await connector.fetchTVEpisodDetail(apiKey: CredentialConstant.apiKey, id: item.id)
                self.categories = tvEpisodDetail?.genres.map { $0.name }
            } else {
                print("Unknown media type: \(mediaType)")
            }
            
            let (
                contentRating,
                cast,
                reviews,
                images,
                videos,
                recommendations
            ) = try await (
                ratingTask,
                castTask,
                reviewsTask,
                imagesTask,
                videosTask,
                tvRecommendationsTask
            )
            
            self.contentRating = contentRating
            self.cast = cast ?? []
            self.reviewCount = reviews?.totalResults ?? 0
            self.reviews = reviews?.results ?? []
            self.backdrops = images?.backdrops ?? []
            self.posters = images?.posters ?? []
            self.videos = videos ?? []
            self.trailer = videos?.first(where: { $0.type == "Trailer" })
            self.recommendationsResults = recommendations ?? []
            
            
        } catch {
            print(error.localizedDescription)
        }
        
        isLoading = false
    }
    
    private func fetchVideos() async -> [Video]? {
        let mediaType = item.inferredMediaType
        
        guard mediaType != .unknown else {
            return nil
        }
        
        let response = try? await connector.fetchVideoDetails(apiKey: CredentialConstant.apiKey, id: item.id, mediaType: mediaType.rawValue)
        return response?.results
    }
    
    private func fetchImages() async -> ImagesResponse? {
        let mediaType = item.inferredMediaType
        
        guard mediaType != .unknown else {
            return nil
        }
        
        return try? await connector.fetchImages(apiKey: CredentialConstant.apiKey, id: item.id, mediaType: mediaType.rawValue)
    }
    
    private func fetchContentRating() async -> String? {
        let mediaType = item.inferredMediaType
        
        guard mediaType != .unknown else {
            return nil
        }
        
        do {
            if mediaType.rawValue == MediaType.tv.rawValue {
                let response = try await connector.fetchTVContentRatings(apiKey: CredentialConstant.apiKey, id: item.id)
                return response.results.first(where: { $0.countryCode == "US" })?.rating
                
            } else if mediaType.rawValue == MediaType.movie.rawValue {
                let response = try await connector.fetchMovieReleaseDates(apiKey: CredentialConstant.apiKey, id: item.id)
                
                if let usResult = response.results.first(where: { $0.countryCode == "US" }) {
                    if let usRating = usResult.releaseDates.first(where: { ($0.certification ?? "").isEmpty == false }) {
                        return usRating.certification
                    }
                }
                
                for result in response.results {
                    if let anyRating = result.releaseDates.first(where: { ($0.certification ?? "").isEmpty == false }) {
                        return anyRating.certification
                    }
                }
            }
            return nil
        } catch {
            return nil
        }
    }
    
    private func fetchCast() async -> [CastMember]? {
        let mediaType = item.inferredMediaType
        
        guard mediaType != .unknown else {
            return nil
        }
        
        let response = try? await connector.fetchCredits(
            apiKey: CredentialConstant.apiKey,
            id: item.id,
            mediaType: mediaType.rawValue
        )
        
        if let cast = response?.cast {
            return Array(cast.prefix(15))
        } else {
            return nil
        }
    }
    
    private func fetchReviews() async -> ReviewResponse? {
        let mediaType = item.inferredMediaType
        
        guard mediaType != .unknown else {
            return nil
        }
        
        return try? await connector.fetchReviews(
            apiKey: CredentialConstant.apiKey,
            id: item.id,
            mediaType: mediaType.rawValue
        )
    }
    
    private func fetchRecommendations() async -> [ListItem]? {
        let mediaType = item.inferredMediaType
        
        guard mediaType != .unknown else {
            return nil
        }
        
        let response = try? await connector.fetchRecommendations(
            apiKey: CredentialConstant.apiKey,
            id: item.id,
            mediaType: mediaType.rawValue
        )
        
        if let recommendations = response?.results {
            return Array(recommendations.prefix(15))
        } else {
            return nil
        }
    }
    
    static var mock: DetailViewModel {
        let mockItem = ListItem(
            id: 119051,
            overview: "Smart, sarcastic and a little dead inside...",
            popularity: 374.7,
            mediaType: MediaType.tv,
            posterPath: "/36xXlhEpQqVVPuiZhfoQuaY4OlA.jpg",
            profilePath: "/36xXlhEpQqVVPuiZhfoQuaY4OlA.jpg",
            voteAverage: 8.4,
            knownForDepartment: "Acting",
            voteCount: 9767,
            knownFor: [ListItem(
                id: 119051,
                overview: "Smart, sarcastic and a little dead inside...",
                popularity: 374.7,
                mediaType: MediaType.tv,
                posterPath: "/36xXlhEpQqVVPuiZhfoQuaY4OlA.jpg",
                profilePath: "/36xXlhEpQqVVPuiZhfoQuaY4OlA.jpg",
                voteAverage: 8.4,
                knownForDepartment: "Acting",
                voteCount: 9767,
                knownFor: [],
                title: "Wednesday",
                releaseDate: "2022-11-23",
                name: "Wednesday",
                firstAirDate: "2022-11-23",
                character: "Actor"
            )],
            title: "Wednesday",
            releaseDate: "2022-11-23",
            name: "Wednesday",
            firstAirDate: "2022-11-23",
            character: "Actor"
        )
        let viewModel = DetailViewModel(item: mockItem)
        viewModel.trailer = Video(
            name: "Official Trailer",
            key: "d9erkpdh5o0",
            site: "YouTube",
            type: "Trailer"
        )
        
        viewModel.categories = ["Action", "Adventure", "Animation", "Comedy"]
        
        viewModel.tvEpisodDetail = TVEpisodDetailResponse(
            genres: [Genre(
                id: 1,
                name: "Documentary"
            )],
            overview: "",
            numberOfSeasons: 1,
            numberOfEpisodes: 1,
            lastEpisodeToAir: nil,
        posterPath: "https://image.tmdb.org/t/p/w185/wC4SeLQyxdqAd5rz2iyA0BZdLmV.jpg",
            seasons: [Season(
                id: 1,
                episodCount: 1,
                name: "2022-11-23",
                seasonNumber: 1,
                airDate: "2022-12-12"
            )]
        )
        
        viewModel.cast = [CastMember(
            id: 1234,
            name: "Test Name",
            profilePath: "https://image.tmdb.org/t/p/w185/alTb0DlcPIbcwM08WSmxFai58sd.jpg",
            character: "Tanjiro Kamado (voice)"
        )]
        
        viewModel.contentRating = "TV-12"
        
        viewModel.reviewCount = 1
        viewModel.reviews = [Review(
            id: "12",
            author: "Test Author",
            content: "Test Content",
        )]
        return viewModel
    }
}

enum DiscussionTab: String, CaseIterable {
    case reviews = "Review"
    case discussions = "Discussions"
}

enum MediaTab: String, CaseIterable {
    case popular = "Most Popular"
    case videos = "Videos"
    case backdrops = "Backdrops"
}
