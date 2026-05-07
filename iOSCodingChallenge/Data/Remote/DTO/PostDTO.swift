//
//  PostDTO.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Foundation

struct PostDTO: Codable, Sendable {
    let userId: Int
    let id: Int
    let title: String
    let body: String
}

