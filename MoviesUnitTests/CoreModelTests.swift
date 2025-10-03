//
//  CoreModelTests.swift
//  Movies
//
//  Created by Andrii on 3/10/25.
//

import XCTest
@testable import Movies

final class CoreModelsTests: XCTestCase {

    func testListItemDisplayNamePrefersTitleThenName() {
        let movie = ListItem(
            id: 1, overview: nil, popularity: 0, mediaType: "movie",
            posterPath: nil, profilePath: nil, voteAverage: 8.0, knownForDepartment: nil,
            voteCount: nil, knownFor: nil, title: "Dune", releaseDate: "2021-10-22",
            name: nil, firstAirDate: nil, character: nil
        )
        XCTAssertEqual(movie.displayName, "Dune")

        let tv = ListItem(
            id: 2, overview: nil, popularity: 0, mediaType: "tv",
            posterPath: nil, profilePath: nil, voteAverage: 8.0, knownForDepartment: nil,
            voteCount: nil, knownFor: nil, title: nil, releaseDate: nil,
            name: "Wednesday", firstAirDate: "2022-11-23", character: nil
        )
        XCTAssertEqual(tv.displayName, "Wednesday")
    }

    func testListItemDisplayMediaTypeInference() {
        XCTAssertEqual(makeItem(mediaType: "movie").displayMediaType, "movie")
        XCTAssertEqual(makeItem(mediaType: "tv").displayMediaType, "tv")
        XCTAssertEqual(makeItem(mediaType: "person").displayMediaType, "person")

        XCTAssertEqual(makeItem(mediaType: nil, knownForDepartment: "Acting").displayMediaType, "person")

        XCTAssertEqual(makeItem(mediaType: nil, title: "Blade Runner").displayMediaType, "movie")
    }

    func testListItemYearTextAndDisplayDate() {
        let item = makeItem(releaseDate: "2023-05-01")
        XCTAssertEqual(item.yearText, "2023")
        XCTAssertEqual(item.displayDate, "2023-05-01")

        let tv = makeItem(title: nil, name: "Killing Eve", firstAirDate: "2018-09-09")
        XCTAssertEqual(tv.yearText, "2020")
        XCTAssertEqual(tv.displayDate, "2020-01-01")

        let unknown = makeItem(releaseDate: nil, firstAirDate: nil)
        XCTAssertEqual(unknown.displayDate, "Unknown")
        XCTAssertEqual(unknown.yearText, "Unkn")
    }

    func testImageURLsBuildCorrectly() {
        let movie = makeItem(posterPath: "/abc.jpg")
        XCTAssertEqual(movie.posterURL?.absoluteString, "https://image.tmdb.org/t/p/w500/abc.jpg")

        let cast = CastMember(id: 10, name: "Actor", profilePath: "/face.jpg", character: nil)
        XCTAssertEqual(cast.profileURL?.absoluteString, "https://image.tmdb.org/t/p/w185/face.jpg")

        let tvDetail = TVEpisodDetailResponse(
            genres: [], overview: "", numberOfSeasons: 1, numberOfEpisodes: 1,
            lastEpisodeToAir: nil, posterPath: "/poster.png", seasons: nil
        )
        XCTAssertEqual(tvDetail.posterURL?.absoluteString, "https://image.tmdb.org/t/p/w185//poster.png")
    }

    func testVideo_youtubeHelpers() {
        let v = Video(name: "Trailer", key: "d9erkpdh5o0", site: "YouTube", type: "Trailer")
        XCTAssertEqual(v.youtubeURL?.absoluteString, "https://www.youtube.com/watch?v=d9erkpdh5o0")
        XCTAssertEqual(v.youtubeThumbnailURL?.absoluteString, "https://img.youtube.com/vi/d9erkpdh5o0/mqdefault.jpg")
    }

    // MARK: - helpers

    private func makeItem(
        id: Int = 1,
        overview: String? = nil,
        popularity: Double = 0,
        mediaType: String? = nil,
        posterPath: String? = nil,
        profilePath: String? = nil,
        voteAverage: Double? = nil,
        knownForDepartment: String? = nil,
        voteCount: Int? = nil,
        knownFor: [ListItem]? = nil,
        title: String? = "Title",
        releaseDate: String? = "2020-01-01",
        name: String? = nil,
        firstAirDate: String? = nil,
        character: String? = nil
    ) -> ListItem {
        ListItem(
            id: id,
            overview: overview,
            popularity: popularity,
            mediaType: mediaType,
            posterPath: posterPath,
            profilePath: profilePath,
            voteAverage: voteAverage,
            knownForDepartment: knownForDepartment,
            voteCount: voteCount,
            knownFor: knownFor,
            title: title,
            releaseDate: releaseDate,
            name: name,
            firstAirDate: firstAirDate,
            character: character
        )
    }
}
