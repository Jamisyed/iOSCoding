//
//  UserSessionStoring.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Foundation

protocol UserSessionStoring {
    var currentUser: User? { get }
    func save(user: User) throws
    func clear()
}

