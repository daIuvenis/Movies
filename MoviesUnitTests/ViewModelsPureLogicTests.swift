//
//  ViewModelsPureLogicTests.swift
//  Movies
//
//  Created by Andrii on 3/10/25.
//

import XCTest
@testable import Movies

@MainActor
final class ViewModelsPureLogicTests: XCTestCase {

    func testDetailViewModelRuntimeTextMovieAndTV() {
        let item = ListItem(
            id: 1, overview: nil, popularity: .zero, mediaType: MediaType.movie,
            posterPath: nil, profilePath: nil, voteAverage: nil, knownForDepartment: nil,
            voteCount: nil, knownFor: nil, title: "X", releaseDate: "2020-01-01",
            name: nil, firstAirDate: nil, character: nil
        )
        let vm = DetailViewModel(item: item)

        vm.movieEpisodDetail = MovieEpisodDetailResponse(genres: [], overview: "", runtime: 123)
        XCTAssertEqual(vm.runtimeText, "123m")

        vm.movieEpisodDetail = nil
        vm.tvEpisodDetail = TVEpisodDetailResponse(
            genres: [], overview: "", numberOfSeasons: 1, numberOfEpisodes: 1,
            lastEpisodeToAir: LastEpisodeToAir(runtime: 47), posterPath: nil, seasons: nil
        )
        XCTAssertEqual(vm.runtimeText, "47m")
    }

    func testDetailViewModelCategoriesMapping() {
        let item = ListItem(
            id: 1, overview: nil, popularity: .zero, mediaType: MediaType.movie,
            posterPath: nil, profilePath: nil, voteAverage: nil, knownForDepartment: nil,
            voteCount: nil, knownFor: nil, title: "X", releaseDate: "2020-01-01",
            name: nil, firstAirDate: nil, character: nil
        )
        let vm = DetailViewModel(item: item)
        vm.movieEpisodDetail = MovieEpisodDetailResponse(
            genres: [Genre(id: 1, name: "Action"), Genre(id: 2, name: "Drama")],
            overview: "", runtime: 100
        )
        vm.tvEpisodDetail = nil
        vm.categories = vm.movieEpisodDetail?.genres.map { $0.name }
        XCTAssertEqual(vm.categories, ["Action", "Drama"])
    }

    func testHomeViewModelComputedLists() {
        let vm = HomeViewModel()
        vm.popularResults = [stubItem(id: 1)]
        vm.onTVResult = [stubItem(id: 2)]
        vm.forRentResult = [stubItem(id: 3)]
        vm.inTheatersResult = [stubItem(id: 4)]

        vm.selectedPopularSection = .popular(type: .onTV)
        XCTAssertEqual(vm.itemsForSelectedPopularType.map(\.id), [2])

        vm.selectedPopularSection = .popular(type: .forRent)
        XCTAssertEqual(vm.itemsForSelectedPopularType.map(\.id), [3])

        vm.selectedPopularSection = .popular(type: .inTheaters)
        XCTAssertEqual(vm.itemsForSelectedPopularType.map(\.id), [4])
    }

    func testHomeViewModelTrailersForSelectedTypeSwitches() {
        let vm = HomeViewModel()
        vm.streamingTrailers = [Video(name: "A", key: "k1", site: "YouTube", type: "Trailer")]
        vm.onTVTrailers = [Video(name: "B", key: "k2", site: "YouTube", type: "Trailer")]
        vm.forRentTrailers = [Video(name: "C", key: "k3", site: "YouTube", type: "Trailer")]
        vm.inTheatersTrailers = [Video(name: "D", key: "k4", site: "YouTube", type: "Trailer")]

        vm.selectedTrailerType = .streaming
        XCTAssertEqual(vm.trailersForSelectedType.first?.name, "A")
        vm.selectedTrailerType = .onTV
        XCTAssertEqual(vm.trailersForSelectedType.first?.name, "B")
        vm.selectedTrailerType = .forRent
        XCTAssertEqual(vm.trailersForSelectedType.first?.name, "C")
        vm.selectedTrailerType = .inTheaters
        XCTAssertEqual(vm.trailersForSelectedType.first?.name, "D")
    }

    func testPersonViewModelKnownForItemsLimitsTo10AndSorted() {
        let vm = PersonViewModel(id: 123)
        vm.movieCredits = (1...8).map { i in stubItem(id: i, releaseDate: "2023-01-\(String(format: "%02d", i))") }
        vm.tvCredits = (9...20).map { i in stubItem(id: i, title: nil, name: "S\(i)", firstAirDate: "2022-12-\(String(format: "%02d", i))") }

        let known = vm.knownForItems
        XCTAssertEqual(known.count, 10)
        let dates = known.map(\.displayDate)
        let sorted = dates.sorted(by: >)
        XCTAssertEqual(dates, sorted)
    }

    // MARK: - helpers
    private func stubItem(id: Int, title: String? = "T\(UUID().uuidString)", name: String? = nil, releaseDate: String? = "2022-01-01", firstAirDate: String? = nil) -> ListItem {
        ListItem(
            id: id, overview: nil, popularity: .zero, mediaType: nil,
            posterPath: nil, profilePath: nil, voteAverage: nil, knownForDepartment: nil,
            voteCount: nil, knownFor: nil, title: title, releaseDate: releaseDate,
            name: name, firstAirDate: firstAirDate, character: nil
        )
    }
}
