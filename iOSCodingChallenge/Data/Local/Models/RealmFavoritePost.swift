//
//  RealmFavoritePost.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Foundation
import RealmSwift

final class RealmFavoritePost: Object {
    @Persisted(primaryKey: true) var key: String
    @Persisted var ownerUserId: String
    @Persisted var postId: Int

    convenience init(ownerUserId: String, postId: Int) {
        self.init()
        self.ownerUserId = ownerUserId
        self.postId = postId
        self.key = "\(ownerUserId)_\(postId)"
    }
}

