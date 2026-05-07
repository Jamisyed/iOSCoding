//
//  LoginViewModel.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Foundation
import RxSwift
import RxCocoa

final class LoginViewModel {
    struct Input {
        let email: Observable<String>
        let password: Observable<String>
        let submitTap: Observable<Void>
    }

    struct Output {
        let isSubmitEnabled: Driver<Bool>
        let didSubmit: Signal<Void>
    }

    private let formValidator: LoginFormValidating
    private let loginUseCase: LoginUseCaseType

    init(
        formValidator: LoginFormValidating,
        loginUseCase: LoginUseCaseType
    ) {
        self.formValidator = formValidator
        self.loginUseCase = loginUseCase
    }

    private struct FormState {
        let email: String
        let password: String
        let isValid: Bool
    }

    func transform(input: Input) -> Output {
        let formState = Observable
            .combineLatest(input.email, input.password)
            .map { [formValidator] email, password in
                FormState(
                    email: email,
                    password: password,
                    isValid: formValidator.isValid(email: email, password: password)
                )
            }
            .distinctUntilChanged { $0.email == $1.email && $0.password == $1.password }
            .share(replay: 1, scope: .whileConnected)

        let isSubmitEnabled = formState
            .map { $0.isValid }
            .distinctUntilChanged()

        let didSubmit = input.submitTap
            .withLatestFrom(formState)
            .filter { $0.isValid }
            .flatMapLatest { [loginUseCase] state in
                loginUseCase
                    .login(email: state.email, password: state.password)
                    .asObservable()
                    .materialize()
            }
            .share()

        let success = didSubmit
            .compactMap { $0.element }

        let didSubmitSignal = success
            .map { _ in () }
            .asSignal(onErrorSignalWith: .empty())

        return Output(
            isSubmitEnabled: isSubmitEnabled.asDriver(onErrorJustReturn: false),
            didSubmit: didSubmitSignal
        )
    }
}
