//
//  ViewController.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import UIKit
import RxCocoa
import RxSwift

class LoginViewController: UIViewController {
    @IBOutlet private weak var emailTextField: UITextField!
    @IBOutlet private weak var passwordTextField: UITextField!
    @IBOutlet private weak var submitButton: UIButton!

    private let disposeBag = DisposeBag()
    private var viewModel: LoginViewModel?
    weak var coordinator: LoginFlowCoordinating?

    func inject(viewModel: LoginViewModel) {
        self.viewModel = viewModel
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        guard viewModel != nil else {
            assertionFailure("LoginViewController dependencies are not configured.")
            return
        }
        configureUI()
        bindViewModel()
    }

    @IBAction func onClickLogin(_ sender: UIButton) {
        
    }

    private func configureUI() {
        title = LocalizationStrings.Login.title

        emailTextField.keyboardType = .emailAddress
        emailTextField.autocapitalizationType = .none
        emailTextField.autocorrectionType = .no
        emailTextField.textContentType = .username
        emailTextField.placeholder = LocalizationStrings.Login.emailPlaceholder

        passwordTextField.isSecureTextEntry = true
        passwordTextField.autocapitalizationType = .none
        passwordTextField.autocorrectionType = .no
        passwordTextField.textContentType = .password
        passwordTextField.placeholder = LocalizationStrings.Login.passwordPlaceholder

        submitButton.setTitle(LocalizationStrings.Login.submitButtonTitle, for: .normal)
    }

    private func bindViewModel() {
        let input = LoginViewModel.Input(
            email: emailTextField.rx.text.orEmpty.asObservable(),
            password: passwordTextField.rx.text.orEmpty.asObservable(),
            submitTap: submitButton.rx.tap.asObservable()
        )

        guard let viewModel else { return }
        let output = viewModel.transform(input: input)

        output.isSubmitEnabled
            .drive(submitButton.rx.isEnabled)
            .disposed(by: disposeBag)

        output.didSubmit
            .emit(with: self, onNext: { owner, _ in
                owner.navigateToTabbar()
            })
            .disposed(by: disposeBag)
    }

    private func navigateToTabbar() {
        coordinator?.didLoginSuccessfully()
    }
}

