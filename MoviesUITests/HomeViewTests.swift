//
//  HomeViewTests.swift
//  Movies
//
//  Created by Andrii on 1/10/25.
//

import XCTest

final class HomeViewTests: BaseTests {
    
    private var homePage: HomePage!
    
    override func setUpWithError() throws {
        try super.setUpWithError()
        homePage = try loginPage.loginAsGuest().get()
    }
    
    override func tearDownWithError() throws {
        try super.tearDownWithError()
    }
    
    @MainActor
    func testOpeningDetailPage() throws {
        let titleOnHomeView = homePage.getFirstPopularMovieTitle()
        let detailPage = homePage.tapOnFirstPopularMovie()
        
        detailPage.verifyTitle(with: titleOnHomeView)
    }
}
