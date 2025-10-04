//
//  KeychainManagerTests.swift
//  Movies
//
//  Created by Andrii on 3/10/25.
//

import XCTest
@testable import Movies

final class KeychainManagerTests: XCTestCase {

    func testSaveLoadDeleteCycle() throws {
        let key = "test_key_\(UUID().uuidString)"
        let value = "secret_\(UUID().uuidString)"

        try KeychainManager.save(key: key, data: value)

        XCTAssertEqual(KeychainManager.load(key: key), value)

        KeychainManager.delete(key: key)
        XCTAssertNil(KeychainManager.load(key: key))
    }

    func testSaveOverwritesPrevious() throws {
        let key = "test_overwrite_\(UUID().uuidString)"
        try KeychainManager.save(key: key, data: "old")
        try KeychainManager.save(key: key, data: "new")
        XCTAssertEqual(KeychainManager.load(key: key), "new")
        KeychainManager.delete(key: key)
    }
}
