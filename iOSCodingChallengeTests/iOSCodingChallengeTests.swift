//
//  iOSCodingChallengeTests.swift
//  iOSCodingChallengeTests
//
//  Created by Syed M Abdul Rehman on 06/05/2026.
//

import XCTest
import RxSwift
@testable import iOSCodingChallenge

final class iOSCodingChallengeTests: XCTestCase {
    private var disposeBag: DisposeBag!

    override func setUp() {
        super.setUp()
        disposeBag = DisposeBag()
    }

    override func tearDown() {
        disposeBag = nil
        super.tearDown()
    }

    func testValidationHelper_EmailAndPasswordValidation() {
        XCTAssertTrue(ValidationHelper.isEmailValid("user@example.com"))
        XCTAssertFalse(ValidationHelper.isEmailValid("not-an-email"))
        XCTAssertFalse(ValidationHelper.isEmailValid(" "))

        XCTAssertTrue(ValidationHelper.isPasswordValid("12345678"))
        XCTAssertTrue(ValidationHelper.isPasswordValid("123456789012345"))
        XCTAssertFalse(ValidationHelper.isPasswordValid("1234567"))
        XCTAssertFalse(ValidationHelper.isPasswordValid("1234567890123456"))
    }

    func testLoginUseCase_SavesUserAndReturnsIt() {
        let expectedUser = User(id: "u1", email: "user@example.com")
        let authRepository = MockAuthRepositoryForTests(result: .success(expectedUser))
        let sessionStore = MockUserSessionStore()
        let sut = LoginUseCase(authRepository: authRepository, sessionStore: sessionStore)

        let expectation = expectation(description: "login succeeds")
        var receivedUser: User?

        sut.login(email: expectedUser.email, password: "12345678")
            .subscribe(
                onSuccess: { user in
                    receivedUser = user
                    expectation.fulfill()
                },
                onFailure: { error in
                    XCTFail("Expected success, got error: \(error)")
                }
            )
            .disposed(by: disposeBag)

        wait(for: [expectation], timeout: 1.0)
        XCTAssertEqual(receivedUser, expectedUser)
        XCTAssertEqual(sessionStore.savedUsers, [expectedUser])
    }

    func testLoginUseCase_ReturnsErrorWhenSessionSaveFails() {
        let expectedUser = User(id: "u1", email: "user@example.com")
        let authRepository = MockAuthRepositoryForTests(result: .success(expectedUser))
        let sessionStore = MockUserSessionStore()
        sessionStore.saveError = TestError.forced
        let sut = LoginUseCase(authRepository: authRepository, sessionStore: sessionStore)

        let expectation = expectation(description: "login fails when save fails")
        var receivedError: Error?

        sut.login(email: expectedUser.email, password: "12345678")
            .subscribe(
                onSuccess: { _ in
                    XCTFail("Expected error but received success")
                },
                onFailure: { error in
                    receivedError = error
                    expectation.fulfill()
                }
            )
            .disposed(by: disposeBag)

        wait(for: [expectation], timeout: 1.0)
        XCTAssertNotNil(receivedError)
        XCTAssertEqual(sessionStore.savedUsers.count, 0)
    }

    func testPostUseCases_DelegateAllRepositoryCalls() {
        let repository = MockPostRepositoryForTests()
        let fetchUseCase = FetchPostsUseCase(postRepository: repository)
        let observeFavoritesUseCase = ObserveFavoritePostsUseCase(postRepository: repository)
        let toggleFavoriteUseCase = ToggleFavoritePostUseCase(postRepository: repository)
        let removeFavoriteUseCase = RemoveFavoritePostUseCase(postRepository: repository)

        let fetchExpectation = expectation(description: "fetch posts")
        fetchUseCase.execute()
            .subscribe(
                onSuccess: { _ in fetchExpectation.fulfill() },
                onFailure: { error in XCTFail("Unexpected fetch error: \(error)") }
            )
            .disposed(by: disposeBag)

        let observeExpectation = expectation(description: "observe favorites")
        observeFavoritesUseCase.execute()
            .take(1)
            .subscribe(onNext: { _ in observeExpectation.fulfill() })
            .disposed(by: disposeBag)

        let toggleExpectation = expectation(description: "toggle favorite")
        toggleFavoriteUseCase.execute(postId: 10)
            .subscribe(
                onCompleted: { toggleExpectation.fulfill() },
                onError: { error in XCTFail("Unexpected toggle error: \(error)") }
            )
            .disposed(by: disposeBag)

        let removeExpectation = expectation(description: "remove favorite")
        removeFavoriteUseCase.execute(postId: 20)
            .subscribe(
                onCompleted: { removeExpectation.fulfill() },
                onError: { error in XCTFail("Unexpected remove error: \(error)") }
            )
            .disposed(by: disposeBag)

        wait(
            for: [fetchExpectation, observeExpectation, toggleExpectation, removeExpectation],
            timeout: 1.0
        )

        XCTAssertEqual(repository.fetchPostsCallCount, 1)
        XCTAssertEqual(repository.observeFavoritePostsCallCount, 1)
        XCTAssertEqual(repository.toggledPostIds, [10])
        XCTAssertEqual(repository.removedPostIds, [20])
    }
}

private enum TestError: Error {
    case forced
}

private final class MockAuthRepositoryForTests: AuthRepository {
    private let result: Result<User, Error>

    init(result: Result<User, Error>) {
        self.result = result
    }

    func login(email: String, password: String) -> Single<User> {
        switch result {
        case .success(let user):
            return .just(user)
        case .failure(let error):
            return .error(error)
        }
    }
}

private final class MockUserSessionStore: UserSessionStoring {
    var currentUser: User?
    var savedUsers: [User] = []
    var saveError: Error?

    func save(user: User) throws {
        if let saveError {
            throw saveError
        }
        savedUsers.append(user)
        currentUser = user
    }

    func clear() {
        currentUser = nil
    }
}

private final class MockPostRepositoryForTests: PostRepository {
    var fetchPostsCallCount = 0
    var observeFavoritePostsCallCount = 0
    var toggledPostIds: [Int] = []
    var removedPostIds: [Int] = []

    func fetchPosts() -> Single<[Post]> {
        fetchPostsCallCount += 1
        return .just([
            Post(id: 1, userId: 1, title: "Title", body: "Body", isFavorite: false),
        ])
    }

    func observeFavoritePosts() -> Observable<[Post]> {
        observeFavoritePostsCallCount += 1
        return .just([
            Post(id: 2, userId: 1, title: "Fav", body: "Fav body", isFavorite: true),
        ])
    }

    func toggleFavorite(postId: Int) -> Completable {
        toggledPostIds.append(postId)
        return .empty()
    }

    func removeFavorite(postId: Int) -> Completable {
        removedPostIds.append(postId)
        return .empty()
    }
}
