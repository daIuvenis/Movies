//
//  CoreModelTests.swift
//  Movies
//
//  Created by Andrii on 3/10/25.
//

import XCTest
@testable import Movies

final class CoreModelsTests: XCTestCase {
    
    private let movieRaw = MediaType.movie.rawValue
    private let personRaw = MediaType.person.rawValue
    private let tvRaw = MediaType.tv.rawValue
    
    func testListItemDisplayName() {
        let itemWithTitleAndName = makeItem(title: "Movie Title", name: "Movie Name")
        XCTAssertEqual(
            itemWithTitleAndName.displayName,
            "Movie Title",
            "DisplayName should prefer 'title' when both 'title' and 'name' are present."
        )
        
        let itemWithTitleOnly = makeItem(title: "Only Title", name: nil)
        XCTAssertEqual(
            itemWithTitleOnly.displayName,
            "Only Title",
            "DisplayName should be 'title' when 'name' is nil."
        )
        
        let itemWithNameOnly = makeItem(title: nil, name: "Only Name")
        XCTAssertEqual(
            itemWithNameOnly.displayName,
            "Only Name",
            "DisplayName should be 'name' when 'title' is nil."
        )
        
        let itemWithoutTitleOrName = makeItem(title: nil, name: nil)
        XCTAssertEqual(
            itemWithoutTitleOrName.displayName,
            "N/A",
            "DisplayName should be 'Unknown' when both 'title' and 'name' are nil."
        )
    }

    func testListItemDisplayMediaTypeInference() {
        XCTAssertEqual(makeItem(mediaType: .movie).displayMediaType, movieRaw)
        XCTAssertEqual(makeItem(mediaType: .tv).displayMediaType, tvRaw)
        XCTAssertEqual(makeItem(mediaType: .person).displayMediaType, personRaw)
        
        XCTAssertEqual(makeItem(mediaType: nil, knownForDepartment: "Acting", title: nil).displayMediaType, personRaw)

        XCTAssertEqual(makeItem(mediaType: nil, title: "Blade Runner").displayMediaType, movieRaw)
        
        XCTAssertEqual(makeItem(mediaType: nil, title: nil, name: "The Bear").displayMediaType, tvRaw)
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
        mediaType: MediaType? = nil,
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
