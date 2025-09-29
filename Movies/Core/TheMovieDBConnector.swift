//
//  TheMovieDBConnector.swift
//  Movies
//
//  Created by Anna Baidakova on 14/09/2025.
//

import Foundation

fileprivate enum ApiConstant {
    static let baseURL = "https://api.themoviedb.org/3"
}

class TheMovieDBConnector {
    func getRequestToken(apiKey: String) async throws -> String {
        let url = URL(string: "\(ApiConstant.baseURL)/authentication/token/new?api_key=\(apiKey)")!
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(TokenResponse.self, from: data)
        
        return response.request_token
    }
    
    func isValidCredentials(apiKey: String, username: String, password: String, requestToken: String) async throws -> Bool {
        let url = URL(string: "\(ApiConstant.baseURL)/authentication/token/validate_with_login?api_key=\(apiKey)")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = [
            "username": username,
            "password": password,
            "request_token": requestToken
        ]
        
        request.httpBody = try JSONEncoder().encode(body)
        
        let (data, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(ValidationResponse.self, from: data)
        
        return response.success
    }
    
    func createSession(apiKey: String, requestToken: String) async throws -> String {
        let url = URL(string: "\(ApiConstant.baseURL)/authentication/session/new?api_key=\(apiKey)")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = ["request_token": requestToken]
        request.httpBody = try JSONEncoder().encode(body)
        
        let (data, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(SessionResponse.self, from: data)
        return response.sessionId
    }
    
    func createGuestSession() async throws -> GuestSessionResponse {
        let url = URL(string: "\(ApiConstant.baseURL)/authentication/guest_session/new")!
        
        var request = URLRequest(url: url)
        
        request.setValue("Bearer \(CredentialConstant.bearerToken)", forHTTPHeaderField: "Authorization")
        
        let (data, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(GuestSessionResponse.self, from: data)
        
        return response
    }
    
    func fetchPopularByType(apiKey: String, page: Int, type: PopularContentType) async throws -> PopularListResponse {
        var urlString: String
        
        switch type {
        case .streaming, .forRent:
            urlString = "\(ApiConstant.baseURL)/discover/\(type.apiPath)?api_key=\(apiKey)&page=\(page)"
            if let monetizationType = type.watchMonetizationType {
                urlString += "&with_watch_monetization_types=\(monetizationType)"
            }
            
        case .onTV:
            urlString = "\(ApiConstant.baseURL)/tv/popular?api_key=\(apiKey)&page=\(page)"
            
        case .inTheaters:
            urlString = "\(ApiConstant.baseURL)/movie/now_playing?api_key=\(apiKey)&page=\(page)"
        }
        
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(PopularListResponse.self, from: data)
        
        return response
    }
    
    func fetchFreeToWatchMoviesByType(apiKey: String, page: Int, type: FreeToWatchType) async throws -> PopularListResponse {
        var urlString: String
        
        switch type {
        case .movies:
            urlString = "\(ApiConstant.baseURL)/discover/movie?with_watch_monetization_types=free|ads&watch_region=US&api_key=\(apiKey)"
        case .tvShows:
            urlString = "\(ApiConstant.baseURL)/discover/tv?with_watch_monetization_types=free|ads&watch_region=US&api_key=\(apiKey)"
            
        }
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(PopularListResponse.self, from: data)
        
        return response
    }
    
    func fetchTrending(apiKey: String, timeWindow: TrendingType) async throws -> PopularListResponse {
        let urlString = "\(ApiConstant.baseURL)/trending/all/\(timeWindow.apiPath)?api_key=\(apiKey)"
        
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(PopularListResponse.self, from: data)
        return response
    }
    
    func fetchVideoDetails(apiKey: String, id: Int, mediaType: String) async throws -> VideoDetailResponse {
        let urlString = "\(ApiConstant.baseURL)/\(mediaType)/\(id)/videos?api_key=\(apiKey)"
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let response = try JSONDecoder().decode(VideoDetailResponse.self, from: data)
            return response
        } catch {
            throw error
        }
    }
    
    func fetchImages(apiKey: String, id: Int, mediaType: String) async throws -> ImagesResponse {
        let urlString = "\(ApiConstant.baseURL)/\(mediaType)/\(id)/images?api_key=\(apiKey)"
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        
        return try JSONDecoder().decode(ImagesResponse.self, from: data)
    }
    
    func fetchMovieEpisodDetail(apiKey: String, id: Int) async throws -> MovieEpisodDetailResponse {
        let urlString = "\(ApiConstant.baseURL)/movie/\(id)?api_key=\(apiKey)"
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        
        return try JSONDecoder().decode(MovieEpisodDetailResponse.self, from: data)
    }
    
    func fetchTVEpisodDetail(apiKey: String, id: Int) async throws -> TVEpisodDetailResponse {
        let urlString = "\(ApiConstant.baseURL)/tv/\(id)?api_key=\(apiKey)"
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        
        return try JSONDecoder().decode(TVEpisodDetailResponse.self, from: data)
    }
    
    func fetchTVContentRatings(apiKey: String, id: Int) async throws -> ContentRatingsResponse {
        let urlString = "\(ApiConstant.baseURL)/tv/\(id)/content_ratings?api_key=\(apiKey)"
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        
        return try JSONDecoder().decode(ContentRatingsResponse.self, from: data)
    }
    
    func fetchMovieReleaseDates(apiKey: String, id: Int) async throws -> ReleaseDatesResponse {
        let urlString = "\(ApiConstant.baseURL)/movie/\(id)/release_dates?api_key=\(apiKey)"
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        
        return try JSONDecoder().decode(ReleaseDatesResponse.self, from: data)
    }
    
    func fetchCredits(apiKey: String, id: Int, mediaType: String) async throws -> CreditsResponse {
        let urlString = "\(ApiConstant.baseURL)/\(mediaType)/\(id)/credits?api_key=\(apiKey)"
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        
        return try JSONDecoder().decode(CreditsResponse.self, from: data)
    }
    
    func fetchReviews(apiKey: String, id: Int, mediaType: String) async throws -> ReviewResponse {
        let urlString = "\(ApiConstant.baseURL)/\(mediaType)/\(id)/reviews?api_key=\(apiKey)"
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        
        return try JSONDecoder().decode(ReviewResponse.self, from: data)
    }
    
    func fetchRecommendations(apiKey: String, id: Int, mediaType: String) async throws -> PopularListResponse {
        let urlString = "\(ApiConstant.baseURL)/\(mediaType)/\(id)/recommendations?api_key=\(apiKey)"
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        
        return try JSONDecoder().decode(PopularListResponse.self, from: data)
    }
    
    func fetchPersonDetails(apiKey: String, id: Int) async throws -> PersonResponse {
        let urlString = "\(ApiConstant.baseURL)/person/\(id)?api_key=\(apiKey)"
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        
        return try JSONDecoder().decode(PersonResponse.self, from: data)
    }
    
    func fetchPersonCasts(apiKey: String, id: Int) async throws -> PersonCastResponse {
        let urlString = "\(ApiConstant.baseURL)/person/\(id)/combined_credits?api_key=\(apiKey)"
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        
        return try JSONDecoder().decode(PersonCastResponse.self, from: data)
    }
    
    func fetchSearchResults(apiKey: String, query: String) async throws -> PopularListResponse {
        guard let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
            throw URLError(.badURL)
        }
        
        let urlString = "\(ApiConstant.baseURL)/search/multi?api_key=\(apiKey)&query=\(encodedQuery)"
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode(PopularListResponse.self, from: data)
    }
    
}

extension TheMovieDBConnector {
    func validateSession(apiKey: String, sessionId: String) async throws -> Bool {
        let url = URL(string: "\(ApiConstant.baseURL)/account?api_key=\(apiKey)&session_id=\(sessionId)")!
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let response = try JSONDecoder().decode(AccountResponse.self, from: data)
            return response.id != nil
        } catch {
            return false
        }
    }
}
