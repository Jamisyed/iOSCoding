//
//  FavoriteViewModel.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Foundation
import RxCocoa
import RxSwift

final class FavoriteViewModel {
    struct Input {
        let deletePostAt: Observable<Int>
    }

    struct Output {
        let favorites: Driver<[PostItemViewData]>
    }

    private let observeFavoritesUseCase: ObserveFavoritePostsUseCaseType
    private let removeFavoriteUseCase: RemoveFavoritePostUseCaseType
    private let disposeBag = DisposeBag()

    init(
        observeFavoritesUseCase: ObserveFavoritePostsUseCaseType,
        removeFavoriteUseCase: RemoveFavoritePostUseCaseType
    ) {
        self.observeFavoritesUseCase = observeFavoritesUseCase
        self.removeFavoriteUseCase = removeFavoriteUseCase
    }

    func transform(input: Input) -> Output {
        let favoritesRelay = BehaviorRelay<[Post]>(value: [])

        observeFavoritesUseCase.execute()
            .bind(to: favoritesRelay)
            .disposed(by: disposeBag)

        input.deletePostAt
            .withLatestFrom(favoritesRelay.asObservable()) { selectedIndex, favorites in
                favorites.indices.contains(selectedIndex) ? favorites[selectedIndex].id : nil
            }
            .compactMap { $0 }
            .flatMapLatest { [removeFavoriteUseCase] postId in
                removeFavoriteUseCase.execute(postId: postId).asObservable()
            }
            .subscribe()
            .disposed(by: disposeBag)

        let favorites = favoritesRelay
            .map {
                $0.map {
                    PostItemViewData(id: $0.id, title: $0.title, body: $0.body, isFavorite: $0.isFavorite)
                }
            }
            .asDriver(onErrorJustReturn: [])

        return Output(favorites: favorites)
    }
}

