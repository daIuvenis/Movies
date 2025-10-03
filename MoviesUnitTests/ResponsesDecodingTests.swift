//
//  ResponsesDecodingTests.swift
//  Movies
//
//  Created by Andrii on 3/10/25.
//

import XCTest
@testable import Movies

final class ResponsesDecodingTests: XCTestCase {
    
    func testSessionResponseDecodesSessionId() throws {
        let json = """
        { "success": true, "session_id": "abc123" }
        """
        let data = Data(json.utf8)
        let decoded = try JSONDecoder().decode(SessionResponse.self, from: data)
        XCTAssertTrue(decoded.success)
        XCTAssertEqual(decoded.sessionId, "abc123")
    }
    
    func testGuestSessionResponseDecodes() throws {
        let json = """
        {
          "success": true,
          "guest_session_id": "guest_456",
          "expires_at": "2099-10-10 10:00:00 UTC"
        }
        """
        let data = Data(json.utf8)
        let decoded = try JSONDecoder().decode(GuestSessionResponse.self, from: data)
        XCTAssertTrue(decoded.success)
        XCTAssertEqual(decoded.guestSessionId, "guest_456")
        XCTAssertEqual(decoded.expiresAt, "2099-10-10 10:00:00 UTC")
    }
    
    func testPopularListResponseDecodesAndMapsTotalPages() throws {
        let json = """
        {
          "page": 1,
          "total_pages": 3,
          "results": [
            { "id": 10, "overview": "o", "popularity": 1.0, "media_type": "movie", "title": "T", "release_date": "2020-01-01" }
          ]
        }
        """
        let data = Data(json.utf8)
        let decoded = try JSONDecoder().decode(PopularListResponse.self, from: data)
        XCTAssertEqual(decoded.page, 1)
        XCTAssertEqual(decoded.totalPages, 3)
        XCTAssertEqual(decoded.results.count, 1)
        XCTAssertEqual(decoded.results.first?.displayMediaType, "movie")
    }
}
