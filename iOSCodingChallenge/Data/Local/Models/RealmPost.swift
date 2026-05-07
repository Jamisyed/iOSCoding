//
//  RealmPost.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Foundation
import RealmSwift

final class RealmPost: Object {
    @Persisted(primaryKey: true) var id: Int
    @Persisted var ownerUserId: String
    @Persisted var userId: Int
    @Persisted var title: String
    @Persisted var body: String
    @Persisted var isFavorite: Bool

    convenience init(
        id: Int,
        ownerUserId: String,
        userId: Int,
        title: String,
        body: String,
        isFavorite: Bool
    ) {
        self.init()
        self.id = id
        self.ownerUserId = ownerUserId
        self.userId = userId
        self.title = title
        self.body = body
        self.isFavorite = isFavorite
    }
}

