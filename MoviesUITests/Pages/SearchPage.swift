//
//  SearchPage.swift
//  Movies
//
//  Created by Andrii on 2/10/25.
//

import XCTest

class SearchPage: BasePage {
    
    override init(app: XCUIApplication) {
        super.init(app: app)
    }
    
    var searchBar: XCUIElement {
        app.searchFields["Search"]
    }
    var discoverTitle: XCUIElement {
        app.staticTexts[Accessibility.SearchViewIds.discoverTitle]
    }
    func movieElement(at index: Int) -> XCUIElement { app.buttons["\(Accessibility.SearchViewIds.movie)_\(index)"] }
    func tvShowElement(at index: Int) -> XCUIElement { app.buttons["\(Accessibility.SearchViewIds.tvShow)_\(index)"] }
    func peopleElement(at index: Int) -> XCUIElement { app.buttons["\(Accessibility.SearchViewIds.people)_\(index)"] }
    
    @discardableResult
    func verifySearchBarIsVisible() -> Self {
        XCTAssertTrue(searchBar.waitForExistence(timeout: 5))
        
        return self
    }
    
    @discardableResult
    func verifyDefaultStateOfSearchViewIsPresent() -> Self {
        guard discoverTitle.exists else {
            XCTFail("Discover title is not present")
            return self
        }
        
        XCTAssertEqual(discoverTitle.label, "What's Popular")
        return self
    }
    
    @discardableResult
    func search(for text: String) -> Self {
        searchBar.tap()
        searchBar.typeText(text)
        
        closeSearchKeyboard()
        
        return self
    }
    
    @discardableResult
    func verifyFoundMovie(at index: Int, withTitle title: String) -> Self {
        XCTAssertTrue(movieElement(at: index).waitForExistence(timeout: 5))
        
        let firstMovieTitle = movieElement(at: index).label
        XCTAssertTrue(
            firstMovieTitle.lowercased().contains(title.lowercased()),
            "The title of the first movie is not correct"
        )
        return self
    }
    
    @discardableResult
    func verifyFoundTvShow(at index: Int, withTitle title: String) -> Self {
        let scrollableContainer = app.collectionViews.firstMatch
        scrollToElement(
            tvShowElement(at: index),
            inScrollView: scrollableContainer,
            maxSwipes: 10
        )
        
        
        let firstTvShowTitle = tvShowElement(at: index).label
        XCTAssertTrue(
            firstTvShowTitle.lowercased().contains(title.lowercased()),
            "The title of the first tv show is not correct"
        )
        return self
    }
    
    @discardableResult
    func verifyFoundPeople(at index: Int, withName title: String) -> Self {
        let scrollableContainer = app.collectionViews.firstMatch
        scrollToElement(
            peopleElement(at: index),
            inScrollView: scrollableContainer,
            maxSwipes: 10
        )
        
        
        let peopleName = peopleElement(at: index).label
        XCTAssertTrue(
            peopleName.lowercased().contains(title.lowercased()),
            "The Name of the first people is not correct"
        )
        return self
    }
}
