//
//  SearchViewModel.swift
//  Movies
//
//  Created by Anna Baidakova on 22/09/2025.
//

import Foundation
import Combine

fileprivate enum ApiConstant {
    static let bearerToken = "eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiJiNTNiODk4MGIyZTdiOWU4MjZlMTYwMTY1ZTQxNTk4NCIsIm5iZiI6MTc1Nzg0MzAzMi4xODMsInN1YiI6IjY4YzY4ZTU4OWZjOWNlZDQyMWYyMWI4MyIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.9PuGo1k4uBLGdBUnz6vvA1tCrAg6B6p_hdu6egHF3P0"
    static let baseURL = "https://api.themoviedb.org/3"
    static let baseImageURL = "https://image.tmdb.org/t/p/"
}

@MainActor
final class SearchViewModel: ObservableObject {
    @Published var searchQuery = ""
    @Published var searchResults: [ListItem] = []
    @Published var movies: [ListItem] = []
    @Published var tvShows: [ListItem] = []
    @Published var people: [ListItem] = []
    @Published var isLoading = false
    
    private var cancellables = Set<AnyCancellable>()
    private let connector = TheMovieDBConnector()
    
    init() {
        setupSearchQueryObserver()
    }
    
    func performSearch(query: String) async {
        isLoading = true
        
        clearResults()
        
        do {
            let response = try await connector.fetchSearchResults(apiKey: CredentialConstant.apiKey, query: query)
            
            self.movies = response.results.filter { $0.displayMediaType == "movie" }
            self.tvShows = response.results.filter { $0.displayMediaType == "tv" }
            self.people = response.results.filter { $0.displayMediaType == "person" }
            
        } catch {
            print("Search error: \(error.localizedDescription)")
        }
        
        isLoading = false
    }
    
    private func setupSearchQueryObserver() {
        $searchQuery
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] query in
                Task {
                    if query.isEmpty {
                        self?.clearResults()
                    } else {
                        await self?.performSearch(query: query)
                    }
                }
            }
            .store(in: &cancellables)
    }
    
    private func clearResults() {
        movies = []
        tvShows = []
        people = []
    }
}
