//
//  SearchTests.swift
//  Movies
//
//  Created by Andrii on 2/10/25.
//

class SearchTests: BaseTests {
    private var homePage: HomePage!
    
    override func setUpWithError() throws {
        try super.setUpWithError()
        
        homePage = loginPage.tapRemindLaterButton()
    }
    
    override func tearDownWithError() throws {
        try super.tearDownWithError()
    }
    
    @MainActor
    func testOpeningSearchView() async throws {
        tabBar.verifyTabBarExist()
        let searchView = tabBar.selectSearchTab()
        
        searchView.verifyDefaultStateOfSearchViewIsPresent()
        
    }
    
    @MainActor
    func testSearchMovie() async throws {
        tabBar.verifyTabBarExist()
        let searchView = tabBar.selectSearchTab()
        let movieName = "Venom"
        searchView.search(for: movieName)
        
        searchView.verifyFoundMovie(at: 0, withTitle: movieName)
    }
    
    @MainActor
    func testSearchTvShow() async throws {
        tabBar.verifyTabBarExist()
        let searchView = tabBar.selectSearchTab()
        let tvShowName = "Dexter"
        searchView.search(for: tvShowName)
        
        searchView.verifyFoundTvShow(at: 0, withTitle: tvShowName)
    }
    
    @MainActor
    func testSearchPeople() async throws {
        tabBar.verifyTabBarExist()
        let searchView = tabBar.selectSearchTab()
        let peopleName = "Jenna Ortega"
        searchView.search(for: peopleName)
        
        searchView.verifyFoundPeople(at: 0, withName: peopleName)
    }
    
}
