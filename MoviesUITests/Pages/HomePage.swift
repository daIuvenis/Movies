//
//  HomePage.swift
//  Movies
//
//  Created by Andrii on 1/10/25.
//

import XCTest

class HomePage: BasePage {
    override init(app: XCUIApplication) {
        super.init(app: app)
    }
    
    var popularList: XCUIElement {
        app.scrollViews[Accessibility.HomeViewIds.popularList]
    }
    var firstPopularMovie: XCUIElement {
        popularList.buttons["\(Accessibility.HomeViewIds.movie)_0"]
    }
    var firstPopularMovieTitle: XCUIElement {
        firstPopularMovie.staticTexts["\(Accessibility.HomeViewIds.titleLabel)_0"]
    }
    
    @discardableResult
    func verifyPopularListIsExist() -> Self {
        XCTAssertTrue(popularList.exists)
        
        return self
    }
    
    @discardableResult
    func tapOnFirstPopularMovie() -> DetailPage {
        firstPopularMovie.tap()
        
        return DetailPage(app: app)
    }
    
    @discardableResult
    func getFirstPopularMovieTitle() -> String {
        guard firstPopularMovieTitle.exists else {
            XCTFail("The first popular movie title is not exist")
            return ""
        }
        
        return firstPopularMovieTitle.label
    }
    
}
