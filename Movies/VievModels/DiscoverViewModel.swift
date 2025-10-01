//
//  DiscoverViewModel.swift
//  Movies
//
//  Created by Anna Baidakova on 22/09/2025.
//

import Foundation

@MainActor
class DiscoverViewModel: ObservableObject {
    @Published var items: [ListItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    let sectionType: SectionType
    
    private var currentPage = 1
    private var totalPages = 1
    private var canLoadMorePages = true
    
    private let connector = TheMovieDBConnector()
    
    init(sectionType: SectionType) {
        self.sectionType = sectionType
    }
    
    func loadContent() async {
        guard !isLoading, canLoadMorePages else { return }
        isLoading = true
        
        do {
            let response: PopularListResponse
            
            switch sectionType {
                
            case .popular(let type):
                response = try await connector.fetchPopularByType(
                    apiKey: CredentialConstant.apiKey,
                    page: currentPage,
                    type: type
                )
                
            case .freeToWatch(let type):
                response = try await connector.fetchFreeToWatchMoviesByType(
                    apiKey: CredentialConstant.apiKey,
                    page: currentPage,
                    type: type
                )
                
            case .trending(let type):
                response = try await connector.fetchTrending(
                    apiKey: CredentialConstant.apiKey,
                    timeWindow: type
                )
            }
            
            items.append(contentsOf: response.results)
            
            totalPages = response.totalPages
            
            if currentPage >= totalPages {
                canLoadMorePages = false
            }
            currentPage += 1
            
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}
