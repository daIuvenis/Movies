//
//  SearchViewModel.swift
//  Movies
//
//  Created by Anna Baidakova on 22/09/2025.
//

import Foundation
import Combine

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
            let response = try await connector.fetchSearchResults(apiKey: Constant.API.apiKey, query: query)
            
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
