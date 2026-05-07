//
//  MockAuthRepository.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Foundation
import RxSwift

final class MockAuthRepository: AuthRepository {

    func login(email: String, password: String) -> Single<User> {
        let id = UserIdHelper.generateShortId(from: email)
        return Single.just(User(id: id, email: email))
    }
}
