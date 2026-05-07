//
//  PostRepository.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Foundation
import RxSwift

protocol PostRepository {
    func fetchPosts() -> Single<[Post]>
    func observeFavoritePosts() -> Observable<[Post]>
    func toggleFavorite(postId: Int) -> Completable
    func removeFavorite(postId: Int) -> Completable
}

