//
//  Abstractions.swift
//  Movies
//
//  Created by Andrii on 4/10/25.
//

import Foundation

protocol KeychainStoring {
    func save(key: String, data: String) throws
    func load(key: String) -> String?
    func delete(key: String)
}
struct RealKeychainStore: KeychainStoring {
    func save(key: String, data: String) throws { try KeychainManager.save(key: key, data: data) }
    func load(key: String) -> String? { KeychainManager.load(key: key) }
    func delete(key: String) { KeychainManager.delete(key: key) }
}

protocol DefaultsStoring {
    func string(forKey: String) -> String?
    func set(_ value: Any?, forKey: String)
    func removeObject(forKey: String)
}
struct UserDefaultsStore: DefaultsStoring {
    func string(forKey: String) -> String? { UserDefaults.standard.string(forKey: forKey) }
    func set(_ value: Any?, forKey: String) { UserDefaults.standard.set(value, forKey: forKey) }
    func removeObject(forKey: String) { UserDefaults.standard.removeObject(forKey: forKey) }
}

protocol DateProviding { var now: Date { get } }
struct SystemClock: DateProviding { var now: Date { Date() } }
