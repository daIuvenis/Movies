//
//  GuestSessionExpiryParser.swift
//  Movies
//
//  Created by Andrii on 4/10/25.
//

import Foundation

enum GuestSessionExpiryParser {
    static func parse(_ s: String) -> Date? {
        let trimmed = s.trimmingCharacters(in: .whitespacesAndNewlines)

        let dfUTC = DateFormatter()
        dfUTC.locale = Locale(identifier: "en_US_POSIX")
        dfUTC.timeZone = TimeZone(secondsFromGMT: 0)
        dfUTC.dateFormat = "yyyy-MM-dd HH:mm:ss 'UTC'"
        if let d = dfUTC.date(from: trimmed) { return d }

        let dfOffset = DateFormatter()
        dfOffset.locale = Locale(identifier: "en_US_POSIX")
        dfOffset.dateFormat = "yyyy-MM-dd HH:mm:ss Z"
        if let d = dfOffset.date(from: trimmed) { return d }

        let iso = ISO8601DateFormatter()
        if let d = iso.date(from: trimmed) { return d }

        let normalized = trimmed.replacingOccurrences(of: " UTC", with: " +0000")
        return dfOffset.date(from: normalized)
    }
}
