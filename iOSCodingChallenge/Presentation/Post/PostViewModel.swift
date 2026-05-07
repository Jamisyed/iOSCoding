//
//  PostViewModel.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Foundation
import RxCocoa
import RxSwift

final class PostViewModel {
    struct Input {
        let loadTrigger: Observable<Void>
        let selectPostAt: Observable<Int>
    }

    struct Output {
        let posts: Driver<[PostItemViewData]>
        let isLoading: Driver<Bool>
        let error: Signal<String>
    }

    private let fetchPostsUseCase: FetchPostsUseCaseType
    private let toggleFavoriteUseCase: ToggleFavoritePostUseCaseType
    private let disposeBag = DisposeBag()

    init(
        fetchPostsUseCase: FetchPostsUseCaseType,
        toggleFavoriteUseCase: ToggleFavoritePostUseCaseType
    ) {
        self.fetchPostsUseCase = fetchPostsUseCase
        self.toggleFavoriteUseCase = toggleFavoriteUseCase
    }

    func transform(input: Input) -> Output {
        let postsRelay = BehaviorRelay<[Post]>(value: [])
        let loadingCounter = BehaviorRelay<Int>(value: 0)
        let errorRelay = PublishRelay<String>()

        let loadPosts = input.loadTrigger
            .flatMapLatest { [fetchPostsUseCase] in
                fetchPostsUseCase.execute()
                    .asObservable()
                    .materialize()
            }
            .share(replay: 1, scope: .whileConnected)

        loadPosts
            .compactMap(\.element)
            .bind(to: postsRelay)
            .disposed(by: disposeBag)

        loadPosts
            .compactMap(\.error)
            .map(\.localizedDescription)
            .bind(to: errorRelay)
            .disposed(by: disposeBag)

        let togglePosts = input.selectPostAt
            .withLatestFrom(postsRelay.asObservable()) { index, posts in
                posts.indices.contains(index) ? posts[index].id : nil
            }
            .compactMap { $0 }
            .flatMapLatest { [toggleFavoriteUseCase, fetchPostsUseCase] postId in
                toggleFavoriteUseCase.execute(postId: postId)
                    .andThen(fetchPostsUseCase.execute())
                    .asObservable()
                    .materialize()
            }
            .share(replay: 1, scope: .whileConnected)

        togglePosts
            .compactMap(\.element)
            .bind(to: postsRelay)
            .disposed(by: disposeBag)

        togglePosts
            .compactMap(\.error)
            .map(\.localizedDescription)
            .bind(to: errorRelay)
            .disposed(by: disposeBag)

        let startedLoading = input.loadTrigger.map { 1 }

        let finishedLoading = loadPosts.map { _ in -1 }

        Observable.merge(startedLoading, finishedLoading)
            .withLatestFrom(loadingCounter.asObservable()) { change, current in
                max(0, current + change)
            }
            .bind(to: loadingCounter)
            .disposed(by: disposeBag)

        let posts = postsRelay
            .map {
                $0.map {
                    PostItemViewData(
                        id: $0.id,
                        title: $0.title,
                        body: $0.body,
                        isFavorite: $0.isFavorite
                    )
                }
            }
            .asDriver(onErrorJustReturn: [])

        let isLoading = loadingCounter
            .map { $0 > 0 }
            .distinctUntilChanged()
            .asDriver(onErrorJustReturn: false)

        let error = errorRelay.asSignal()
        return Output(posts: posts, isLoading: isLoading, error: error)
    }
}

