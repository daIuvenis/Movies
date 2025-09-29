//
//  HomeViewModel.swift
//  Movies
//
//  Created by Anna Baidakova on 14/09/2025.
//

import Foundation

@MainActor
class HomeViewModel: ObservableObject {
    @Published var selectedPopularSection: SectionType = .popular(type: .streaming)
    @Published var popularResults: [ListItem] = []
    @Published var onTVResult: [ListItem] = []
    @Published var forRentResult: [ListItem] = []
    @Published var inTheatersResult: [ListItem] = []
    
    @Published var selectedFreeSection: SectionType = .freeToWatch(type: .movies)
    @Published var freeMoviesResults: [ListItem] = []
    @Published var freeTVShowsResults: [ListItem] = []
    
    @Published var selectedTrendingSection: SectionType = .trending(type: .today)
    @Published var trendingTodayResults: [ListItem] = []
    @Published var trendingThisWeekResults: [ListItem] = []
    
    @Published var selectedTrailerType: PopularContentType = .streaming
    @Published var streamingTrailers: [Video] = []
    @Published var onTVTrailers: [Video] = []
    @Published var forRentTrailers: [Video] = []
    @Published var inTheatersTrailers: [Video] = []
    
    @Published var errorMessage: String?
    
    private let connector = TheMovieDBConnector()
    
    var itemsForSelectedPopularType: [ListItem] {
        if case .popular(let type) = selectedPopularSection {
            switch type {
            case .streaming: return popularResults
            case .onTV: return onTVResult
            case .forRent: return forRentResult
            case .inTheaters: return inTheatersResult
            }
        }
        return []
    }
    
    var itemsForSelectedFreeType: [ListItem] {
        if case .freeToWatch(let type) = selectedFreeSection {
            switch type {
            case .movies: return freeMoviesResults
            case .tvShows: return freeTVShowsResults
            }
        }
        return []
    }
    
    var itemsForSelectedTrendingType: [ListItem] {
        if case .trending(let type) = selectedTrendingSection {
            switch type {
            case .today: return trendingTodayResults
            case .thisWeek: return trendingThisWeekResults
            }
        }
        return []
    }
    
    var trailersForSelectedType: [Video] {
        switch selectedTrailerType {
        case .streaming: return streamingTrailers
        case .onTV: return onTVTrailers
        case .forRent: return forRentTrailers
        case .inTheaters: return inTheatersTrailers
        }
    }
    
    func loadAllContent() async {
        do {
            async let popularTask = loadContent(for: .streaming)
            async let onTVTask = loadContent(for: .onTV)
            async let forRentTask = loadContent(for: .forRent)
            async let inTheatersTask = loadContent(for: .inTheaters)
            async let freeMoviesTask = connector.fetchFreeToWatchMoviesByType(apiKey: CredentialConstant.apiKey, page: 1, type: .movies)
            async let freeTVShowsTask = connector.fetchFreeToWatchMoviesByType(apiKey: CredentialConstant.apiKey, page: 1, type: .tvShows)
            async let trendingTodayTask = connector.fetchTrending(apiKey: CredentialConstant.apiKey, timeWindow: .today)
            async let trendingThisWeekTask = connector.fetchTrending(apiKey: CredentialConstant.apiKey, timeWindow: .thisWeek)
            
            let (
                popularData, onTVData, forRentData, inTheatersData,
                freeMoviesData, freeTVShowsData,
                trendingTodayData, trendingThisWeekData
            ) = try await (
                popularTask, onTVTask, forRentTask, inTheatersTask,
                freeMoviesTask.results, freeTVShowsTask.results,
                trendingTodayTask.results, trendingThisWeekTask.results
            )
            
            self.popularResults = popularData
            self.onTVResult = onTVData
            self.forRentResult = forRentData
            self.inTheatersResult = inTheatersData
            self.freeMoviesResults = freeMoviesData
            self.freeTVShowsResults = freeTVShowsData
            self.trendingTodayResults = trendingTodayData
            self.trendingThisWeekResults = trendingThisWeekData
            
            self.streamingTrailers = await fetchLatestTrailers(from: popularData)
            self.onTVTrailers = await fetchLatestTrailers(from: onTVData)
            self.forRentTrailers = await fetchLatestTrailers(from: forRentData)
            self.inTheatersTrailers = await fetchLatestTrailers(from: inTheatersData)
            
            self.objectWillChange.send()
                        
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }
    
    private func loadContent(for type: PopularContentType) async throws -> [ListItem] {
        let response = try await connector.fetchPopularByType(
            apiKey: CredentialConstant.apiKey,
            page: 1,
            type: type
        )
        return response.results
    }
    
    private func fetchLatestTrailers(from movies: [ListItem]) async -> [Video] {
        let moviesToFetch = Array(movies.prefix(15))
        
        do {
            let fetchedTrailers: [Video] = await withTaskGroup(of: Video?.self) { group in
                var trailers = [Video?]()
                
                for movie in moviesToFetch {
                    group.addTask {
                        do {
                            let videos = try await self.connector.fetchVideoDetails(
                                apiKey: CredentialConstant.apiKey,
                                id: movie.id,
                                mediaType: movie.displayMediaType ?? "tv"
                            )
                            return videos.results.first(where: {
                                $0.type == "Trailer" || $0.type == "Teaser"
                            })
                        } catch {
                            return nil
                        }
                    }
                }
                
                for await trailer in group {
                    trailers.append(trailer)
                }
                
                return trailers.compactMap { $0 }
            }
            
            return fetchedTrailers
            
        } catch {
            return []
        }
    }
}

enum SectionType {
    case popular(type: PopularContentType)
    case freeToWatch(type: FreeToWatchType)
    case trending(type: TrendingType)
    
    var title: String {
        switch self {
        case .popular: return "What's Popular"
        case .freeToWatch: return "Free To Watch"
        case .trending: return "Trending"
        }
    }
}

enum PopularContentType: String, CaseIterable {
    case streaming = "Streaming"
    case onTV = "On TV"
    case forRent = "For Rent"
    case inTheaters = "In Theaters"
    
    var apiPath: String {
        switch self {
        case .streaming, .forRent, .inTheaters:
            return "movie"
        case .onTV:
            return "tv"
        }
    }
    
    var watchMonetizationType: String? {
        switch self {
        case .streaming:
            return "flatrate"
        case .forRent:
            return "rent"
        case .onTV, .inTheaters:
            return nil
        }
    }
    
}

enum FreeToWatchType: String, CaseIterable {
    case movies = "Movies"
    case tvShows = "TV Shows"
    
    var apiPath: String {
        switch self {
        case .movies:
            return "movie"
        case .tvShows:
            return "tv"
        }
    }
}

enum TrendingType: String, CaseIterable {
    case today = "Today"
    case thisWeek = "This Week"
    
    var apiPath: String {
        switch self {
        case .today:
            return "day"
        case .thisWeek:
            return "week"
        }
    }
}
