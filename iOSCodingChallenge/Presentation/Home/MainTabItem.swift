//
//  MainTabItem.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Foundation

enum MainTabItem {
    case posts
    case favourites

    var title: String {
        switch self {
        case .posts:
            return LocalizationStrings.TabBar.postsTitle
        case .favourites:
            return LocalizationStrings.TabBar.favoritesTitle
        }
    }

    var imageName: String {
        switch self {
        case .posts:
            return "text.document"
        case .favourites:
            return "star"
        }
    }

    var selectedImageName: String {
        switch self {
        case .posts:
            return "text.document.fill"
        case .favourites:
            return "star.fill"
        }
    }
}
