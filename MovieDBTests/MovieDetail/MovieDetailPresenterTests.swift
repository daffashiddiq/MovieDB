//
//  MovieDetailPresenterTests.swift
//  MovieDBTests
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation
import Testing
@testable import MovieDB

@MainActor
@Suite("MovieDetail presenter")
struct MovieDetailPresenterTests {

    // MARK: - Helpers

    private let service = MockMovieService()
    private let router = SpyMovieDetailRouter()

    private func makeSUT() -> MovieDetailPresenter {
        MovieDetailPresenter(movie: .stub(id: 550, title: "Fight Club"),
                             interactor: MovieDetailInteractor(service: service),
                             router: router)
    }

    /// Makes all three requests succeed; individual tests override what they need.
    private func succeedAll() {
        service.detailResult = .success(.stub())
        service.trailersResult = .success([.stub()])
        service.reviewsResult = .success(.stub([.stub()]))
    }

    private func loadedReviews(_ sut: MovieDetailPresenter) -> [ReviewRowDisplayModel] {
        if case .loaded(let reviews) = sut.reviews { return reviews }
        return []
    }

    // MARK: - Header and detail

    @Test("Shows the list data immediately, before anything loads")
    func headerFromListData() {
        let sut = makeSUT()

        #expect(sut.header.title == "Fight Club")
        #expect(sut.header.genres.isEmpty)
        #expect(sut.detailStatus == .idle)
    }

    @Test("The detail response upgrades the header")
    func detailUpgradesHeader() async {
        succeedAll()
        let sut = makeSUT()

        await sut.onAppear()

        #expect(sut.detailStatus == .loaded)
        #expect(sut.header.genres == ["Drama"])
        #expect(sut.header.metaLine == "1999 · 2h 19m")
    }

    @Test("A failing section doesn't block the others")
    func sectionsFailIndependently() async {
        succeedAll()
        service.detailResult = .failure(APIError.noInternet)
        let sut = makeSUT()

        await sut.onAppear()

        #expect(sut.detailStatus == .failed(APIError.noInternet.userMessage))
        #expect(sut.header.title == "Fight Club")          // list data is kept
        #expect(sut.trailer == .loadingPlayer(.stub()))
        #expect(loadedReviews(sut).count == 1)
    }

    @Test("A 404 shows the not-found state")
    func notFound() async {
        succeedAll()
        service.detailResult = .failure(APIError.notFound)
        let sut = makeSUT()

        await sut.onAppear()

        #expect(sut.isNotFound)
    }

    @Test("Appearing again doesn't reload sections that already loaded")
    func onAppearLoadsOnce() async {
        succeedAll()
        let sut = makeSUT()

        await sut.onAppear()
        await sut.onAppear()

        #expect(service.detailCallCount == 1)
        #expect(service.trailersCallCount == 1)
        #expect(service.reviewsCalls.count == 1)
    }

    // MARK: - Trailer

    @Test("Starts the first trailer and marks it playing when the player is ready")
    func trailerPlays() async {
        succeedAll()
        service.trailersResult = .success([.stub(key: "first"), .stub(key: "second")])
        let sut = makeSUT()

        await sut.onAppear()
        #expect(sut.trailer == .loadingPlayer(.stub(key: "first")))

        sut.playerDidBecomeReady()
        #expect(sut.trailer == .playing(.stub(key: "first")))
    }

    @Test("No trailers shows unavailable")
    func noTrailers() async {
        succeedAll()
        service.trailersResult = .success([])
        let sut = makeSUT()

        await sut.onAppear()

        #expect(sut.trailer == .unavailable)
    }

    @Test("A blocked embed offers to open YouTube")
    func blockedTrailerOpensYouTube() async {
        succeedAll()
        let sut = makeSUT()
        await sut.onAppear()

        sut.playerDidFail(code: 150)
        #expect(sut.trailer == .blocked(.stub()))

        sut.didTapWatchOnYouTube()
        #expect(router.openedURLs == [URL(string: "https://www.youtube.com/watch?v=abc123")!])
    }

    @Test("A failed trailer request can be retried")
    func trailerRetry() async {
        succeedAll()
        service.trailersResult = .failure(APIError.timeout)
        let sut = makeSUT()

        await sut.onAppear()
        #expect(sut.trailer == .failed)

        service.trailersResult = .success([.stub()])
        await sut.didTapRetryTrailer()
        #expect(sut.trailer == .loadingPlayer(.stub()))
    }

    // MARK: - Reviews

    @Test("Loads the first page of reviews for this movie")
    func reviewsFirstPage() async {
        succeedAll()
        let sut = makeSUT()

        await sut.onAppear()

        #expect(service.reviewsCalls.first?.movieId == 550)
        #expect(service.reviewsCalls.first?.page == 1)
        #expect(loadedReviews(sut).count == 1)
    }

    @Test("Show more toggles a review open and closed")
    func toggleExpand() async throws {
        succeedAll()
        let sut = makeSUT()
        await sut.onAppear()
        let review = try #require(loadedReviews(sut).first)

        #expect(!sut.isExpanded(review))
        sut.didToggleReview(review)
        #expect(sut.isExpanded(review))
        sut.didToggleReview(review)
        #expect(!sut.isExpanded(review))
    }
}
