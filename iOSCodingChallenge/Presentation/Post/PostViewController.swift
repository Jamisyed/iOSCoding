//
//  PostViewController.swift
//  iOSCodingChallenge
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import RxCocoa
import RxSwift
import UIKit

final class PostViewController: UIViewController {
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    private let disposeBag = DisposeBag()
    private let loadTrigger = PublishRelay<Void>()
    private let selectedIndex = PublishRelay<Int>()
    private var viewModel: PostViewModel?
    private weak var coordinator: MainFlowCoordinating?
    var items: [PostItemViewData] = []

    func inject(
        viewModel: PostViewModel,
        coordinator: MainFlowCoordinating?
    ) {
        self.viewModel = viewModel
        self.coordinator = coordinator
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        guard viewModel != nil else {
            assertionFailure("PostViewController dependencies are not configured.")
            return
        }
        title = LocalizationStrings.TabBar.postsTitle
        configureNavigationBar()
        configureTableView()
        bindViewModel()
    }

    private func configureNavigationBar() {
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: LocalizationStrings.Common.logout,
            style: .plain,
            target: self,
            action: #selector(onTapLogout)
        )
    }

    private func configureTableView() {
        view.addSubview(tableView)
        view.addSubview(loadingIndicator)
        view.backgroundColor = .systemGroupedBackground
        tableView.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])

        tableView.register(PostTableViewCell.self, forCellReuseIdentifier: PostTableViewCell.reuseIdentifier)
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.backgroundColor = .systemGroupedBackground
    }

    private func bindViewModel() {
        let input = PostViewModel.Input(
            loadTrigger: loadTrigger.asObservable(),
            selectPostAt: selectedIndex.asObservable()
        )
        guard let viewModel else { return }
        let output = viewModel.transform(input: input)

        output.posts
            .drive(with: self) { owner, posts in
                owner.items = posts
                owner.tableView.reloadData()
            }
            .disposed(by: disposeBag)

        output.isLoading
            .drive(with: self) { _, _ in
            }
            .disposed(by: disposeBag)

        output.error
            .emit(with: self) { owner, message in
                AlertHelper.presentAlert(on: owner, title: LocalizationStrings.Common.error, message: message)
            }
            .disposed(by: disposeBag)

        rx.sentMessage(#selector(UIViewController.viewWillAppear(_:)))
            .map { _ in () }
            .bind(to: loadTrigger)
            .disposed(by: disposeBag)

        tableView.rx.itemSelected
            .do(onNext: { [weak self] indexPath in
                self?.tableView.deselectRow(at: indexPath, animated: true)
            })
            .map(\.row)
            .bind(to: selectedIndex)
            .disposed(by: disposeBag)
    }

    @objc private func onTapLogout() {
        AlertHelper.presentConfirmationAlert(
            on: self,
            title: LocalizationStrings.Post.logoutConfirmationTitle,
            message: LocalizationStrings.Post.logoutConfirmationMessage,
            confirmTitle: LocalizationStrings.Common.logout,
            cancelTitle: LocalizationStrings.Common.cancel,
            confirmStyle: .destructive,
            onConfirm: { [weak self] in
                self?.coordinator?.didRequestLogout()
            }
        )
    }
}

