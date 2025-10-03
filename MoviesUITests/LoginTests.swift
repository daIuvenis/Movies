//
//  MoviesUITests.swift
//  MoviesUITests
//
//  Created by Andrii on 1/10/25.
//

import XCTest

enum Credentials {
    static let invalidUsername = "test@test.com"
    static let validUsername = "TestMovieFox"
    static let invalidPassword = "123"
    static let validPassword = "Qazwsx12!"
}

class LoginTests: BaseTests {
    
    override func setUpWithError() throws {
        try super.setUpWithError()
    }
    
    override func tearDownWithError() throws {
        try super.tearDownWithError()
    }
    
    @MainActor
    func testLoginWithValidData() throws {
        loginPage.fillUsernameField(with: Credentials.validUsername)
        loginPage.fillPassword(with: Credentials.validPassword)
        let loginResult = loginPage.tapLoginButton()
        
        switch loginResult {
        case .success(let homePage):
            homePage.verifyPopularListIsExist()
        case .failure(let error):
            XCTFail("Login test failed with error: \(error)")
        }
        
    }
    
    @MainActor
    func testLoginWithInvalidData() throws {
        loginPage.fillUsernameField(with: Credentials.invalidUsername)
        loginPage.fillPassword(with: Credentials.invalidPassword)
        let loginResult = loginPage.tapLoginButton()
        
        switch loginResult {
        case .success:
            XCTFail("Login should have failed but it succeeded.")
        case .failure:
            loginPage.closeInvalidCredentialsView()
        }
    }
    
}
