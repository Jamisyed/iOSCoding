//
//  AuthRepository.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Foundation
import RxSwift

protocol AuthRepository {
    func login(email: String, password: String) -> Single<User>
}

