//
//  UserIdHelper.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Foundation
import CryptoKit

enum UserIdHelper {
    static func generateShortId(from email: String) -> String {
        let normalized = email
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        let hash = SHA256.hash(data: Data(normalized.utf8))

        // Convert first 4 bytes into an integer
        let number = hash.prefix(4).reduce(0) { ($0 << 8) | UInt32($1) }

        // Limit to 4 digits
        let shortId = number

        return String(format: "%04d", shortId) // always 4 digits (e.g., 0037)
    }
}

