//
//  PostRepositoryImpl.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Foundation
import RxSwift

final class PostRepositoryImpl: PostRepository {
    private let remoteDataSource: PostRemoteDataSourcing
    private let localDataSource: PostLocalDataSourcing

    init(
        remoteDataSource: PostRemoteDataSourcing,
        localDataSource: PostLocalDataSourcing
    ) {
        self.remoteDataSource = remoteDataSource
        self.localDataSource = localDataSource
    }

    func fetchPosts() -> Single<[Post]> {
        remoteDataSource.fetchPosts()
            .flatMap { [localDataSource] remotePosts in
                localDataSource
                    .save(posts: remotePosts)
                    .andThen(localDataSource.fetchPosts())
            }
            .catch { [localDataSource] _ in
                localDataSource.fetchPosts()
            }
    }

    func observeFavoritePosts() -> Observable<[Post]> {
        localDataSource.observeFavoritePosts()
    }

    func toggleFavorite(postId: Int) -> Completable {
        localDataSource.toggleFavorite(postId: postId)
    }

    func removeFavorite(postId: Int) -> Completable {
        localDataSource.removeFavorite(postId: postId)
    }
}

