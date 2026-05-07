//
//  PostUseCase.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Foundation
import RxSwift

protocol FetchPostsUseCaseType {
    func execute() -> Single<[Post]>
}

protocol ObserveFavoritePostsUseCaseType {
    func execute() -> Observable<[Post]>
}

protocol ToggleFavoritePostUseCaseType {
    func execute(postId: Int) -> Completable
}

protocol RemoveFavoritePostUseCaseType {
    func execute(postId: Int) -> Completable
}

struct FetchPostsUseCase: FetchPostsUseCaseType {
    private let postRepository: PostRepository

    init(postRepository: PostRepository) {
        self.postRepository = postRepository
    }

    func execute() -> Single<[Post]> {
        postRepository.fetchPosts()
    }
}

struct ObserveFavoritePostsUseCase: ObserveFavoritePostsUseCaseType {
    private let postRepository: PostRepository

    init(postRepository: PostRepository) {
        self.postRepository = postRepository
    }

    func execute() -> Observable<[Post]> {
        postRepository.observeFavoritePosts()
    }
}

struct ToggleFavoritePostUseCase: ToggleFavoritePostUseCaseType {
    private let postRepository: PostRepository

    init(postRepository: PostRepository) {
        self.postRepository = postRepository
    }

    func execute(postId: Int) -> Completable {
        postRepository.toggleFavorite(postId: postId)
    }
}

struct RemoveFavoritePostUseCase: RemoveFavoritePostUseCaseType {
    private let postRepository: PostRepository

    init(postRepository: PostRepository) {
        self.postRepository = postRepository
    }

    func execute(postId: Int) -> Completable {
        postRepository.removeFavorite(postId: postId)
    }
}

