//
//  LoginFormValidator.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Foundation

protocol LoginFormValidating {
    func isValid(email: String, password: String) -> Bool
}

struct LoginFormValidator: LoginFormValidating {
    func isValid(email: String, password: String) -> Bool {
        ValidationHelper.isEmailValid(email) && ValidationHelper.isPasswordValid(password)
    }
}

