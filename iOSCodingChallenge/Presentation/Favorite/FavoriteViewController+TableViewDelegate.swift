//
//  FavoriteViewController+TableViewDelegate.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import RxCocoa
import UIKit

extension FavoriteViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: PostTableViewCell.reuseIdentifier,
            for: indexPath
        )
        let item = items[indexPath.row]
        (cell as? PostTableViewCell)?.configure(with: item, showsFavoriteIcon: false)
        return cell
    }
}

extension FavoriteViewController: UITableViewDelegate {
    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: LocalizationStrings.Common.delete) { [weak self] _, _, completion in
            self?.showDeleteConfirmation(for: indexPath.row, completion: completion)
        }
        return UISwipeActionsConfiguration(actions: [deleteAction])
    }

    private func showDeleteConfirmation(
        for row: Int,
        completion: @escaping (Bool) -> Void
    ) {
        AlertHelper.presentConfirmationAlert(
            on: self,
            title: LocalizationStrings.Favorite.removeConfirmationTitle,
            message: LocalizationStrings.Favorite.removeConfirmationMessage,
            confirmTitle: LocalizationStrings.Common.delete,
            cancelTitle: LocalizationStrings.Common.cancel,
            confirmStyle: .destructive,
            onConfirm: { [weak self] in
                self?.deleteIndex.accept(row)
            },
            completion: completion
        )
    }
}

