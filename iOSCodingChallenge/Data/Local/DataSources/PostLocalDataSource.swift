//
//  PostLocalDataSource.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Foundation
import Realm
import RealmSwift
import RxSwift

protocol PostLocalDataSourcing {
    func save(posts: [PostDTO]) -> Completable
    func fetchPosts() -> Single<[Post]>
    func observeFavoritePosts() -> Observable<[Post]>
    func toggleFavorite(postId: Int) -> Completable
    func removeFavorite(postId: Int) -> Completable
}

final class PostLocalDataSource: PostLocalDataSourcing {
    private let realmProvider: RealmProviding
    private let sessionStore: UserSessionStoring

    init(
        realmProvider: RealmProviding,
        sessionStore: UserSessionStoring
    ) {
        self.realmProvider = realmProvider
        self.sessionStore = sessionStore
    }

    func save(posts: [PostDTO]) -> Completable {
        Completable.create { [realmProvider, sessionStore] completable in
            do {
                let realm = try realmProvider.makeRealm()
                let currentUserId = sessionStore.currentUser?.id ?? "anonymous"
                let favoritePostIds = Set(
                    realm.objects(RealmFavoritePost.self)
                        .where { $0.ownerUserId == currentUserId }
                        .map(\.postId)
                )

                let localPosts = posts.map { post in
                    RealmPost(
                        id: post.id,
                        ownerUserId: "",
                        userId: post.userId,
                        title: post.title,
                        body: post.body,
                        isFavorite: favoritePostIds.contains(post.id)
                    )
                }

                try realm.write {
                    realm.add(localPosts, update: .modified)
                }
                completable(.completed)
            } catch {
                completable(.error(error))
            }

            return Disposables.create()
        }
    }

    func fetchPosts() -> Single<[Post]> {
        Single.create { [realmProvider, sessionStore] single in
            do {
                let realm = try realmProvider.makeRealm()
                let currentUserId = sessionStore.currentUser?.id ?? "anonymous"
                let favoritePostIds = Set(
                    realm.objects(RealmFavoritePost.self)
                        .where { $0.ownerUserId == currentUserId }
                        .map(\.postId)
                )

                let posts = realm.objects(RealmPost.self)
                    .sorted(byKeyPath: "id", ascending: true)
                    .map { Self.mapToEntity($0, isFavorite: favoritePostIds.contains($0.id)) }
                single(.success(Array(posts)))
            } catch {
                single(.failure(error))
            }

            return Disposables.create()
        }
    }

    func observeFavoritePosts() -> Observable<[Post]> {
        Observable.create { [realmProvider, sessionStore] observer in
            do {
                let realm = try realmProvider.makeRealm()
                let currentUserId = sessionStore.currentUser?.id ?? "anonymous"
                let favorites = realm.objects(RealmFavoritePost.self)
                    .where { $0.ownerUserId == currentUserId }
                    .sorted(byKeyPath: "postId", ascending: true)

                let emitFavorites: () -> Void = {
                    let favoriteIds = Array(favorites.map(\.postId))
                    guard !favoriteIds.isEmpty else {
                        observer.onNext([])
                        return
                    }

                    let posts = realm.objects(RealmPost.self)
                        .filter("id IN %@", favoriteIds)
                        .sorted(byKeyPath: "id", ascending: true)
                        .map { Self.mapToEntity($0, isFavorite: true) }
                    observer.onNext(Array(posts))
                }

                emitFavorites()

                let token = favorites.observe { change in
                    switch change {
                    case .initial, .update:
                        emitFavorites()
                    case let .error(error):
                        observer.onError(error)
                    }
                }

                return Disposables.create {
                    token.invalidate()
                }
            } catch {
                observer.onError(error)
                return Disposables.create()
            }
        }
    }

    func toggleFavorite(postId: Int) -> Completable {
        Completable.create { [realmProvider, sessionStore] completable in
            do {
                let realm = try realmProvider.makeRealm()
                let currentUserId = sessionStore.currentUser?.id ?? "anonymous"
                let key = "\(currentUserId)_\(postId)"
                let favorite = realm.object(ofType: RealmFavoritePost.self, forPrimaryKey: key)

                try realm.write {
                    if let favorite {
                        realm.delete(favorite)
                    } else {
                        realm.add(RealmFavoritePost(ownerUserId: currentUserId, postId: postId), update: .modified)
                    }
                }
                completable(.completed)
            } catch {
                completable(.error(error))
            }
            return Disposables.create()
        }
    }

    func removeFavorite(postId: Int) -> Completable {
        Completable.create { [realmProvider, sessionStore] completable in
            do {
                let realm = try realmProvider.makeRealm()
                let currentUserId = sessionStore.currentUser?.id ?? "anonymous"
                let key = "\(currentUserId)_\(postId)"
                guard let favorite = realm.object(ofType: RealmFavoritePost.self, forPrimaryKey: key) else {
                    completable(.completed)
                    return Disposables.create()
                }

                try realm.write {
                    realm.delete(favorite)
                }
                completable(.completed)
            } catch {
                completable(.error(error))
            }
            return Disposables.create()
        }
    }

     private static func mapToEntity(_ post: RealmPost, isFavorite: Bool) -> Post {
        Post(
            id: post.id,
            userId: post.userId,
            title: post.title,
            body: post.body,
            isFavorite: isFavorite
        )
    }
}

