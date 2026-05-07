//
//  AlertHelper.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import UIKit

enum AlertHelper {
    static func presentAlert(
        on viewController: UIViewController,
        title: String,
        message: String,
        actionTitle: String = LocalizationStrings.Common.ok,
        actionStyle: UIAlertAction.Style = .default,
        onAction: (() -> Void)? = nil
    ) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: actionTitle, style: actionStyle) { _ in
            onAction?()
        })
        viewController.present(alert, animated: true)
    }

    static func presentConfirmationAlert(
        on viewController: UIViewController,
        title: String,
        message: String,
        confirmTitle: String = LocalizationStrings.Common.delete,
        cancelTitle: String = LocalizationStrings.Common.cancel,
        confirmStyle: UIAlertAction.Style = .destructive,
        onConfirm: (() -> Void)? = nil,
        completion: ((Bool) -> Void)? = nil
    ) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)

        alert.addAction(UIAlertAction(title: cancelTitle, style: .cancel) { _ in
            completion?(false)
        })

        alert.addAction(UIAlertAction(title: confirmTitle, style: confirmStyle) { _ in
            onConfirm?()
            completion?(true)
        })

        viewController.present(alert, animated: true)
    }
}

