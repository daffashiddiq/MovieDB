//
//  GenreListPresenterTests.swift
//  MovieDBTests
//
//  Created by Daffashiddiq on 08/12/26.
//

import Testing
@testable import MovieDB

@MainActor
@Suite("GenreList presenter")
struct GenreListPresenterTests {

    // MARK: - Helpers

    private let service = MockMovieService()
    private let router = SpyGenreListRouter()

    /// Uses the real interactor, so its sorting rule is covered too.
    private func makeSUT() -> GenreListPresenter {
        GenreListPresenter(interactor: GenreListInteractor(service: service), router: router)
    }

    // MARK: - Tests

    @Test("Loads genres sorted alphabetically")
    func loadsSortedGenres() async {
        service.genresResult = .success([
            Genre(id: 18, name: "Drama"),
            Genre(id: 28, name: "action"),
            Genre(id: 35, name: "Comedy"),
        ])
        let sut = makeSUT()

        await sut.onAppear()

        #expect(sut.state == .loaded([
            Genre(id: 28, name: "action"),
            Genre(id: 35, name: "Comedy"),
            Genre(id: 18, name: "Drama"),
        ]))
    }

    @Test("Shows empty state when there are no genres")
    func emptyState() async {
        service.genresResult = .success([])
        let sut = makeSUT()

        await sut.onAppear()

        #expect(sut.state == .empty)
    }

    @Test("Shows an error, then recovers on retry")
    func errorThenRetry() async {
        service.genresResult = .failure(APIError.noInternet)
        let sut = makeSUT()

        await sut.onAppear()
        #expect(sut.state == .error(APIError.noInternet.userMessage))

        service.genresResult = .success([Genre(id: 28, name: "Action")])
        await sut.didTapRetry()

        #expect(sut.state == .loaded([Genre(id: 28, name: "Action")]))
        #expect(service.fetchGenresCallCount == 2)
    }

    @Test("Cancellation is not shown as an error")
    func cancellationResetsToIdle() async {
        service.genresResult = .failure(CancellationError())
        let sut = makeSUT()

        await sut.onAppear()

        #expect(sut.state == .idle)
    }

    @Test("Appearing again does not reload")
    func onAppearLoadsOnce() async {
        service.genresResult = .success([Genre(id: 28, name: "Action")])
        let sut = makeSUT()

        await sut.onAppear()
        await sut.onAppear()

        #expect(service.fetchGenresCallCount == 1)
    }

    @Test("Selecting a genre navigates to its movies")
    func selectNavigates() {
        let action = Genre(id: 28, name: "Action")
        let sut = makeSUT()

        sut.didSelect(action)

        #expect(router.navigatedGenres == [action])
    }
}
