//
//  DetailPage.swift
//  Movies
//
//  Created by Andrii on 1/10/25.
//

import XCTest

class DetailPage: BasePage {
    override init(app: XCUIApplication) {
        super.init(app: app)
    }
    
    var titleLabe: XCUIElement {
        app.staticTexts[Accessibility.DetailViewIds.titleLabel]
    }
    
    var backButton: XCUIElement {
        app.navigationBars.buttons[Accessibility.DetailViewIds.backButton]
    }
    
    @discardableResult
    func verifyTitle(with title: String) -> Self {
        guard titleLabe.exists else {
            XCTFail("Title label is missing")
            return self
        }
        XCTAssertEqual(titleLabe.label, title, "Title is not correct")
        return self
    }
    
}
