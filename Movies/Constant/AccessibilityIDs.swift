//
//  AccessibilityIDs.swift
//  Movies
//
//  Created by Andrii on 1/10/25.
//

enum Accessibility {
    
    enum LoginViewIds {
        static let usernameTextField = "usernameTextField"
        static let passwordTextField = "passwordTextField"
        static let loginButton = "loginButton"
        static let remindLaterButton = "remindLaterButton"
        static let invalidCredentialsView = "invalidCredentialsView"
        static let closeInvalidCredentialsViewButton = "closeInvalidCredentialsViewButton"
    }
    
    enum HomeViewIds {
        static let popularList = "popularList"
        static let movie = "movie"
        static let titleLabel = "titleLabel"
    }
    
    enum DetailViewIds {
        static let backButton = "backButton"
        static let titleLabel = "titleLabel"
        static let seriesCastsScrollView = "seriesCastsScrollView"
    }
    
    enum ProfileViewIds {
        static let logoutButton: String = "logoutButton"
    }
    
    enum TabBarIds {
        static let homeTab = "homeTab"
        static let searchTab = "searchTab"
        static let createTab = "createTab"
        static let profileTab = "profileTab"
    }
    
    enum SearchViewIds {
        static let searchBar = "searchBar"
        static let movie = "movie"
        static let tvShow = "tvShow"
        static let people = "people"
        static let discoverTitle = "discoverTitle"
        static let itemTitleLabel = "itemTitleLabel"
    }
}
