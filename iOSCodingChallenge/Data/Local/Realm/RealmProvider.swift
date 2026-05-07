//
//  RealmProvider.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Foundation
import RealmSwift

protocol RealmProviding {
    func makeRealm() throws -> Realm
}

final class RealmProvider: RealmProviding {
    func makeRealm() throws -> Realm {
        try Realm()
    }
}

