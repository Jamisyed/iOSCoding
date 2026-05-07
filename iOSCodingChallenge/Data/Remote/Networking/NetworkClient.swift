//
//  NetworkClient.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Alamofire
import Foundation

protocol NetworkClient {
    func request(_ convertible: URLRequestConvertible) -> DataRequest
}

final class AlamofireNetworkClient: NetworkClient {
    private let session: Session

    init(session: Session = .default) {
        self.session = session
    }

    func request(_ convertible: URLRequestConvertible) -> DataRequest {
        session.request(convertible)
    }
}

