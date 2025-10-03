//
//  BaseTests.swift
//  Movies
//
//  Created by Andrii on 2/10/25.
//

import XCTest

class BaseTests: XCTestCase {
    
    var app: XCUIApplication!
    var loginPage: LoginPage!
    var tabBar: TabBar!
    
    override func setUpWithError() throws {
        app = XCUIApplication()
        app.launch()
        continueAfterFailure = false
        
        loginPage = LoginPage(app: app)
        tabBar = TabBar(app: app)
        
        ensureUserIsLoggedOut()
    }
    
    override func tearDownWithError() throws {
        ensureUserIsLoggedOut()
        
        app = nil
        loginPage = nil
        tabBar = nil
    }
    
    
    func ensureUserIsLoggedOut() {
        if tabBar.verifyTabBarExist() {
            
            tabBar.selectProfileTab()
            let logoutResult = tabBar.logout()
            switch logoutResult {
            case .success:
                print("Logout successful.")
            case .failure(let error):
                XCTFail("Logout failed unexpectedly with error: \(error)")
            }
        } else {
            print("User is already logged out.")
        }
    }
}
