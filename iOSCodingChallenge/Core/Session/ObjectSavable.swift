//
//  ObjectSavable.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Foundation

protocol ObjectSavable {
    func saveObject<T: Encodable>(_ object: T, forKey: String) throws
    func getObject<T: Decodable>(_ type: T.Type, forKey: String) throws -> T?
    func removeStoredObject(forKey key: String)
}

final class UserDefaultsObjectStore: ObjectSavable {
    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    func saveObject<T: Encodable>(_ object: T, forKey: String) throws {
        let data = try JSONEncoder().encode(object)
        userDefaults.set(data, forKey: forKey)
    }

    func getObject<T: Decodable>(_ type: T.Type, forKey: String) throws -> T? {
        guard let data = userDefaults.data(forKey: forKey) else { return nil }
        return try JSONDecoder().decode(type, from: data)
    }

    func removeStoredObject(forKey key: String) {
        userDefaults.removeObject(forKey: key)
    }
}

