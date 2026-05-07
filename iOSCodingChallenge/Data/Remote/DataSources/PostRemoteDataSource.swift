//
//  PostRemoteDataSource.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Alamofire
import Foundation
import RxSwift

protocol PostRemoteDataSourcing {
    func fetchPosts() -> Single<[PostDTO]>
}

final class PostRemoteDataSource: PostRemoteDataSourcing {
    private let networkClient: NetworkClient

    init(networkClient: NetworkClient) {
        self.networkClient = networkClient
    }

    func fetchPosts() -> Single<[PostDTO]> {
        Single.create { [networkClient] single in
            let request = networkClient.request(JSONPlaceholderRouter.posts)
                .validate()
                .responseData { response in
                    switch response.result {
                    case let .success(data):
                        do {
                            let posts = try JSONDecoder().decode([PostDTO].self, from: data)
                            single(.success(posts))
                        } catch {
                            single(.failure(error))
                        }
                    case let .failure(error):
                        single(.failure(error))
                    }
                }

            return Disposables.create {
                request.cancel()
            }
        }
    }
}

