//
//  FavoriteViewController.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import RxCocoa
import RxSwift
import UIKit

final class FavoriteViewController: UIViewController {
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let disposeBag = DisposeBag()
    let deleteIndex = PublishRelay<Int>()
    private var viewModel: FavoriteViewModel?
    var items: [PostItemViewData] = []

    func inject(viewModel: FavoriteViewModel) {
        self.viewModel = viewModel
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        guard viewModel != nil else {
            assertionFailure("FavoriteViewController dependencies are not configured.")
            return
        }
        title = LocalizationStrings.TabBar.favoritesTitle
        configureTableView()
        bindViewModel()
    }

    private func configureTableView() {
        view.addSubview(tableView)
        view.backgroundColor = .systemGroupedBackground
        tableView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])

        tableView.register(PostTableViewCell.self, forCellReuseIdentifier: PostTableViewCell.reuseIdentifier)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorStyle = .none
        tableView.backgroundColor = .systemGroupedBackground
    }

    private func bindViewModel() {
        let input = FavoriteViewModel.Input(deletePostAt: deleteIndex.asObservable())
        guard let viewModel else { return }
        let output = viewModel.transform(input: input)

        output.favorites
            .drive(with: self) { owner, favorites in
                owner.items = favorites
                owner.tableView.reloadData()
            }
            .disposed(by: disposeBag)
    }
}

