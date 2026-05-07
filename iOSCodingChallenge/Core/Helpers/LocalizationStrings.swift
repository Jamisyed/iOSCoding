//
//  LocalizationStrings.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import Foundation

enum LocalizationStrings {
    enum TabBar {
        static var postsTitle: String {
            NSLocalizedString("tabbar.posts.title", comment: "Posts tab title")
        }

        static var favoritesTitle: String {
            NSLocalizedString("tabbar.favorites.title", comment: "Favorites tab title")
        }
    }

    enum Common {
        static var cancel: String { NSLocalizedString("common.cancel", comment: "Cancel action title") }
        static var delete: String { NSLocalizedString("common.delete", comment: "Delete action title") }
        static var logout: String { NSLocalizedString("common.logout", comment: "Logout action title") }
        static var error: String { NSLocalizedString("common.error", comment: "Error title") }
        static var ok: String { NSLocalizedString("common.ok", comment: "OK action title") }
    }

    enum Login {
        static var title: String { NSLocalizedString("login.title", comment: "Login screen title") }
        static var emailPlaceholder: String { NSLocalizedString("login.email.placeholder", comment: "Email placeholder") }
        static var passwordPlaceholder: String {
            NSLocalizedString("login.password.placeholder", comment: "Password placeholder")
        }
        static var submitButtonTitle: String { NSLocalizedString("login.submit.title", comment: "Submit button title") }
    }

    enum Post {
        static var logoutConfirmationTitle: String {
            NSLocalizedString("post.logout_confirmation.title", comment: "Logout confirmation title")
        }

        static var logoutConfirmationMessage: String {
            NSLocalizedString("post.logout_confirmation.message", comment: "Logout confirmation message")
        }
    }

    enum Favorite {
        static var removeConfirmationTitle: String {
            NSLocalizedString("favorite.remove_confirmation.title", comment: "Favorite remove confirmation title")
        }

        static var removeConfirmationMessage: String {
            NSLocalizedString("favorite.remove_confirmation.message", comment: "Favorite remove confirmation message")
        }
    }
}

