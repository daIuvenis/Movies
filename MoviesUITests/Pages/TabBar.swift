//
//  TabBar.swift
//  Movies
//
//  Created by Andrii on 1/10/25.
//

import XCTest

enum LogoutError: Error {
    case logoutButtonDidNotExist
    case loginPageDidNotAppear
}

class TabBar: BasePage {
    override init(app: XCUIApplication) {
        super.init(app: app)
    }
    
    private var homeButton: XCUIElement {
        app.tabBars.buttons[Accessibility.TabBarIds.homeTab]
    }
    private var searchButton: XCUIElement {
        app.tabBars.buttons[Accessibility.TabBarIds.searchTab]
    }
    private var createButton: XCUIElement {
        app.tabBars.buttons[Accessibility.TabBarIds.createTab]
    }
    private var profileButton: XCUIElement {
        app.tabBars.buttons["Profile"]
    }
    var logoutButton: XCUIElement {
        app.buttons[Accessibility.ProfileViewIds.logoutButton]
    }
    
    @discardableResult
    func verifyTabBarExist() -> Bool {
        return profileButton.waitForExistence(timeout: 5)
    }
    
    @discardableResult
    func selectProfileTab() -> Self {
        if profileButton.waitForExistence(timeout: 5) {
            profileButton.tap()
        } else {
            XCTFail("Profile tab is not available")
        }
        
        return self
    }
    
    @discardableResult
    func selectSearchTab() -> SearchPage {
        if searchButton.waitForExistence(timeout: 5) {
            searchButton.tap()
        } else {
            XCTFail("Search tab is not available")
        }
        
        return SearchPage(app: app)
    }
    
    @discardableResult
    func logout() -> Result<LoginPage, LogoutError> {
        guard logoutButton.exists else {
            XCTFail("Logout button is not available")
            return .failure(.logoutButtonDidNotExist)
        }
        
        logoutButton.tap()
        
        let loginPage = LoginPage(app: app)
        if loginPage.usernameTextField.waitForExistence(timeout: 5) || loginPage.loginButton.waitForExistence(timeout: 5) {
            return .success(loginPage)
        } else {
            return .failure(.loginPageDidNotAppear)
        }
    }
    
}
