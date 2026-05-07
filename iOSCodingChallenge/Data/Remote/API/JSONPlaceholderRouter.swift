//
//  JSONPlaceholderRouter.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Alamofire
import Foundation

enum JSONPlaceholderRouter: URLRequestConvertible {
    case posts
    case comments(postId: Int)

    private var baseURL: String { "https://jsonplaceholder.typicode.com" }

    private var path: String {
        switch self {
        case .posts:
            return "/posts"
        case let .comments(postId):
            return "/posts/\(postId)/comments"
        }
    }

    private var method: HTTPMethod { .get }

    func asURLRequest() throws -> URLRequest {
        let url = try (baseURL + path).asURL()
        var request = URLRequest(url: url)
        request.method = method
        return request
    }
}

