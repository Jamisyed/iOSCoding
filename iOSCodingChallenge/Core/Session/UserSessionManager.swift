//
//  UserSessionManager.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Foundation

private enum SessionStorageKey {
    static let currentUser = "current_user"
}

final class UserSessionManager: UserSessionStoring {
    private let storage: ObjectSavable
    private let userKey = SessionStorageKey.currentUser

    init(storage: ObjectSavable = UserDefaultsObjectStore()) {
        self.storage = storage
    }

    var currentUser: User? {
        try? storage.getObject(User.self, forKey: userKey)
    }

    func save(user: User) throws {
        try storage.saveObject(user, forKey: userKey)
    }

    func clear() {
        storage.removeStoredObject(forKey: userKey)
    }
}

