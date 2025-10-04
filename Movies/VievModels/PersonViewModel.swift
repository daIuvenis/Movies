//
//  PersonViewModel.swift
//  Movies
//
//  Created by Anna Baidakova on 20/09/2025.
//

import Foundation

@MainActor
final class PersonViewModel: ObservableObject {
    let id: Int
    
    init(id: Int) {
        self.id = id
    }
    
    @Published var person: PersonResponse?
    @Published var movieCredits: [ListItem] = []
    @Published var tvCredits: [ListItem] = []
    
    var knownForItems: [ListItem] {
        let allCredits = (movieCredits + tvCredits).sorted {
            ($0.displayDate) > ($1.displayDate)
        }
        return Array(allCredits.prefix(10))
    }
    
    var actingItems: [ListItem] {
        return (movieCredits + tvCredits).sorted {
            ($0.displayDate) > ($1.displayDate)
        }
    }
    
    private let connector = TheMovieDBConnector()
    
    func loadAllContent() async {
        async let personTask = loadPerson(id: id)
        async let creditsTask: () = fetchCredits()
        
        self.person = await personTask
        await creditsTask
    }
    
    private func loadPerson(id: Int) async -> PersonResponse? {
        return try? await connector.fetchPersonDetails(apiKey: CredentialConstant.apiKey, id: id)
    }
    
    private func fetchCredits() async {
        guard let response = try? await connector.fetchPersonCasts(apiKey: CredentialConstant.apiKey, id: id) else {
            return
        }
        
        let movies = response.cast.filter { $0.mediaType == MediaType.movie }
        let tvShows = response.cast.filter { $0.mediaType == MediaType.tv }
        
        let sortedMovies = movies.sorted {
            ($0.displayDate) > ($1.displayDate)
        }
        let sortedTVShows = tvShows.sorted {
            ($0.displayDate) > ($1.displayDate)
        }
        
        self.movieCredits = sortedMovies
        self.tvCredits = sortedTVShows
    }
    
    static var mock: PersonViewModel {
        let viewModel = PersonViewModel(id: 1136406)
        viewModel.person = PersonResponse(
            biography: "Thomas William Hiddleston was born in Westminster, London, to Diana Patricia (Servaes) and James Norman Hiddleston...",
            knownForDepartment: "Acting",
            name: "Tom Hiddleston",
            profilePath: "/qBcrnIYC2kl2rgQ2iGkL32gL3qs.jpg"
        )
        return viewModel
    }
}
