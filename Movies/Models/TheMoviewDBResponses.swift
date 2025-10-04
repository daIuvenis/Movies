//
//  TheMoviewDBResponses.swift
//  Movies
//
//  Created by Anna Baidakova on 14/09/2025.
//

import Foundation

struct TokenResponse: Codable {
    let success: Bool
    let request_token: String
}

struct ValidationResponse: Codable {
    let success: Bool
}

struct SessionResponse: Codable {
    let success: Bool
    let sessionId: String
    
    enum CodingKeys: String, CodingKey {
        case success
        case sessionId = "session_id"
    }
}

struct GuestSessionResponse: Codable {
    let success: Bool
    let guestSessionId: String
    let expiresAt: String
    
    enum CodingKeys: String, CodingKey {
        case success
        case guestSessionId = "guest_session_id"
        case expiresAt = "expires_at"
    }
}

struct AccountResponse: Codable {
    let id: Int?
}

struct PopularListResponse: Codable {
    let page: Int
    let results: [ListItem]
    let totalPages: Int
    
    enum CodingKeys: String, CodingKey {
        case results, page
        case totalPages = "total_pages"
    }
}

struct ListItem: Codable, Identifiable {
    let id: Int
    let overview: String?
    let popularity: Double
    let mediaType: MediaType?
    let posterPath: String?
    let profilePath: String?
    let voteAverage: Double?
    let knownForDepartment: String?
    let voteCount: Int?
    let knownFor: [ListItem]?
    
    let title: String?
    let releaseDate: String?
    
    let name: String?
    let firstAirDate: String?
    let character: String?
    
    var displayCharacter: String {
        return character ?? "N/A"
    }
    
    var displayName: String {
        return title ?? name ?? "N/A"
    }
    
    var displayDate: String {
        return releaseDate ?? firstAirDate ?? "Unknown"
    }
    
    var posterURL: URL? {
        guard let path = posterPath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w500\(path)")
    }
    
    var profileURL: URL? {
        guard let path = profilePath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w500\(path)")
    }
    
    var scoreProgress: Double {
        return (voteAverage ?? 1.0) / 10.0
    }
    
    var yearText: String {
        guard displayDate.count >= 4 else {
            return "n/d"
        }
        
        return String(displayDate.prefix(4))
    }
    
    var inferredMediaType: MediaType {
        if let explicitType = mediaType, explicitType != .unknown {
            return explicitType
        }
        
        if title != nil {
            return .movie
        }
        if name != nil {
            return .tv
        }
        if knownForDepartment != nil {
            return .person
        }
        
        return .unknown
    }
    
    var displayMediaType: String {
        return inferredMediaType.rawValue
    }
    
    enum CodingKeys: String, CodingKey {
        case id, overview, popularity, title, name, character
        case posterPath = "poster_path"
        case releaseDate = "release_date"
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
        case firstAirDate = "first_air_date"
        case knownForDepartment = "known_for_department"
        case knownFor = "known_for"
        case mediaType = "media_type"
        case profilePath = "profile_path"
    }
}

struct VideoDetailResponse: Codable {
    let id: Int
    let results: [Video]
}

struct Video: Codable, Identifiable {
    var id: String { key }
    
    let name: String
    let key: String
    let site: String
    let type: String
    
    var youtubeURL: URL? {
        return URL(string: "https://www.youtube.com/watch?v=\(key)")!
    }
    
    var youtubeThumbnailURL: URL? {
        guard site == "YouTube" else { return nil }
        return URL(string: "https://img.youtube.com/vi/\(key)/mqdefault.jpg")
    }
}

struct ImagesResponse: Codable {
    let backdrops: [ImageInfo]
    let posters: [ImageInfo]
}

struct ImageInfo: Codable, Identifiable, Hashable {
    let filePath: String
    
    var id: String { filePath }
    
    enum CodingKeys: String, CodingKey {
        case filePath = "file_path"
    }
    
    var imageURL: URL? {
        return URL(string: "https://image.tmdb.org/t/p/w500\(filePath)")
    }
}


struct MovieEpisodDetailResponse: Codable {
    let genres: [Genre]
    let overview: String
    let runtime: Int?
}

struct TVEpisodDetailResponse: Codable {
    let genres: [Genre]
    let overview: String
    let numberOfSeasons: Int
    let numberOfEpisodes: Int
    let lastEpisodeToAir: LastEpisodeToAir?
    let posterPath: String?
    let seasons: [Season]?

    enum CodingKeys: String, CodingKey {
        case genres, overview, seasons
        case numberOfSeasons = "number_of_seasons"
        case numberOfEpisodes = "number_of_episodes"
        case lastEpisodeToAir = "last_episode_to_air"
        case posterPath = "poster_path"
    }
    
    var posterURL: URL? {
        guard let posterPath = posterPath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w185/\(posterPath)")!
    }
}

struct Genre: Codable {
    let id: Int
    let name: String
}

struct LastEpisodeToAir: Codable {
    let runtime: Int
}

struct Season: Codable, Identifiable {
    let id: Int
    let episodCount: Int
    let name: String
    let seasonNumber: Int
    let airDate: String?
    
    enum CodingKeys: String, CodingKey {
        case episodCount = "episode_count"
        case name, id
        case seasonNumber = "season_number"
        case airDate = "air_date"
    }
    
    var yearText: String {
        guard airDate != nil else {
            return "N/A"
        }
        
        return String(airDate!.prefix(4))
    }
}

struct ContentRatingsResponse: Codable {
    let results: [ContentRating]
}


struct ContentRating: Codable {
    let countryCode: String
    let rating: String
    
    enum CodingKeys: String, CodingKey {
        case countryCode = "iso_3166_1"
        case rating
    }
}

struct ReleaseDatesResponse: Codable {
    let results: [ReleaseDateResults]
}

struct ReleaseDateResults: Codable {
    let countryCode: String
    let releaseDates: [ReleaseDates]
    
    enum CodingKeys: String, CodingKey {
        case countryCode = "iso_3166_1"
        case releaseDates = "release_dates"
    }
}

struct ReleaseDates: Codable {
    let certification: String?
    let type: Int
}

struct CreditsResponse: Codable {
    let cast: [CastMember]
}

struct CastMember: Codable, Identifiable {
    let id: Int
    let name: String
    let profilePath: String?
    let character: String?
    
    var profileURL: URL? {
        guard let path = profilePath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w185\(path)")
    }
    
    enum CodingKeys: String, CodingKey {
        case name, character, id
        case profilePath = "profile_path"
    }
}

struct ReviewResponse: Codable {
    let results: [Review]
    let totalResults: Int
    
    enum CodingKeys: String, CodingKey {
        case results
        case totalResults = "total_results"
    }
}

struct Review: Codable, Identifiable {
    let id: String
    let author: String
    let content: String
}

struct PersonResponse: Codable {
    let biography: String
    let knownForDepartment: String
    let name: String
    let profilePath: String?
    
    enum CodingKeys: String, CodingKey {
        case biography, name
        case knownForDepartment = "known_for_department"
        case profilePath = "profile_path"
    }
    
    var profileURL: URL? {
        guard let path = profilePath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w500\(path)")
    }
}

struct PersonCastResponse: Codable {
    let cast: [ListItem]
}

enum MediaType: String, Codable, CaseIterable, Equatable {
    case movie
    case tv
    case person
    
    case unknown
    
    public init(from decoder: Decoder) throws {
        self = (try? MediaType(rawValue: decoder.singleValueContainer().decode(RawValue.self))) ?? .unknown
    }
}
