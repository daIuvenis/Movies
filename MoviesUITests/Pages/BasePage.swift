//
//  BasePage.swift
//  Movies
//
//  Created by Andrii on 2/10/25.
//

import XCTest

class BasePage: XCTest {
    let app: XCUIApplication
        
    init(app: XCUIApplication) {
        self.app = app
    }
    
    func closeSearchKeyboard() {
        let keyboard = app.keyboards.firstMatch
        if keyboard.exists {
            keyboard.buttons["Search"].tap()
        }
    }
    
    func closeLoginKeyboard() {
        let keyboard = app.keyboards.firstMatch
        if keyboard.exists {
            keyboard.buttons["Return"].tap()
        }
    }
    
    func scrollToElement(_ element: XCUIElement, inScrollView scrollView: XCUIElement, maxSwipes: Int = 10) {
        var swipeCount = 0
        
        while !element.isHittable && swipeCount < maxSwipes {
            scrollView.swipeUp()
            swipeCount += 1
        }
    }
}
