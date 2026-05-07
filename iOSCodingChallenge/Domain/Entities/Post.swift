//
//  Post.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Foundation

struct Post: Equatable, Sendable {
    let id: Int
    let userId: Int
    let title: String
    let body: String
    let isFavorite: Bool
}

