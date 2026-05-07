//
//  LoginUseCase.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Foundation
import RxSwift

protocol LoginUseCaseType {
    func login(email: String, password: String) -> Single<User>
}

struct LoginUseCase: LoginUseCaseType {
    private let authRepository: AuthRepository
    private let sessionStore: UserSessionStoring

    init(
        authRepository: AuthRepository,
        sessionStore: UserSessionStoring
    ) {
        self.authRepository = authRepository
        self.sessionStore = sessionStore
    }

    func login(email: String, password: String) -> Single<User> {
        authRepository
            .login(email: email, password: password)
            .flatMap { [sessionStore] user in
                do {
                    try sessionStore.save(user: user)
                    return .just(user)
                } catch {
                    return .error(error)
                }
            }
    }
}

