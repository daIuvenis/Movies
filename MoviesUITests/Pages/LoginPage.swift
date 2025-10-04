//
//  LoginPage.swift
//  Movies
//
//  Created by Andrii on 1/10/25.
//

import XCTest

enum LoginError: Error {
    case invalidCredentials
    case loginPageDidNotExist
    case remindLaterButtonIsNotHittable
}

class LoginPage: BasePage {
    override init(app: XCUIApplication) {
        super.init(app: app)
    }
    
    var usernameTextField: XCUIElement {
        app.textFields[Accessibility.LoginViewIds.usernameTextField]
    }
    var passwordTextField: XCUIElement {
        app.secureTextFields[Accessibility.LoginViewIds.passwordTextField]
    }
    var loginButton: XCUIElement {
        app.buttons[Accessibility.LoginViewIds.loginButton]
    }
    var remindLaterButton: XCUIElement {
        app.buttons[Accessibility.LoginViewIds.remindLaterButton]
    }
    var invalidCredentialsView: XCUIElement {
        app.otherElements[Accessibility.LoginViewIds.invalidCredentialsView]
    }
    var closeInvalidCredentialsViewButton: XCUIElement {
        invalidCredentialsView.buttons[Accessibility.LoginViewIds.closeInvalidCredentialsViewButton]
    }
    
    @discardableResult
    func tapLoginButton() -> Result<HomePage, LoginError> {
        guard loginButton.exists else {
            return .failure(.loginPageDidNotExist)
        }
        
        loginButton.tap()
        
        let homePage = HomePage(app: app)
        
        if homePage.popularList.waitForExistence(timeout: 5) {
            return .success(homePage)
        } else {
            _ = invalidCredentialsView.waitForExistence(timeout: 5)
            return .failure(.invalidCredentials)
        }
    }
    
    @discardableResult
    func tapRemindLaterButton() -> HomePage {
        remindLaterButton.tap()
        
        return HomePage(app: app)
    }
    
    @discardableResult
    func fillUsernameField(with text: String) -> Self {
        typeText(text, into: usernameTextField)
    }
    
    @discardableResult
    func fillPassword(with text: String) -> Self {
        typeText(text, into: passwordTextField)
    }
    
    @discardableResult
    func closeInvalidCredentialsView() -> Self {
        guard invalidCredentialsView.waitForExistence(timeout: 5) else {
            XCTFail("Error view did not appear")
            return self
        }
        guard closeInvalidCredentialsViewButton.waitForExistence(timeout: 3) else {
            XCTFail("Close button of error view does not exist")
            return self
        }
        closeInvalidCredentialsViewButton.tap()
        return self
    }
    
    @discardableResult
    private func typeText(_ text: String, into textField: XCUIElement) -> Self {
        textField.tap()
        textField.typeText(text)
        closeLoginKeyboard()
        
        return self
    }
    
    @discardableResult
    func loginAsGuest() -> Result<HomePage, LoginError> {
        guard remindLaterButton.isHittable else {
            XCTFail("Remind later button is not hittable")
            return .failure(.remindLaterButtonIsNotHittable)
        }
        
        remindLaterButton.tap()
        
        let homePage = HomePage(app: app)
        
        if homePage.popularList.waitForExistence(timeout: 5) {
            return .success(homePage)
        } else {
            _ = remindLaterButton.waitForExistence(timeout: 5)
            return .failure(.remindLaterButtonIsNotHittable)
        }
        
    }
    
}
