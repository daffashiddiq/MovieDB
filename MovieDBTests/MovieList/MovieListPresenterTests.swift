//
//  MovieListPresenterTests.swift
//  MovieDBTests
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation
import Testing
@testable import MovieDB

@MainActor
@Suite("MovieList presenter")
struct MovieListPresenterTests {

    // MARK: - Helpers

    private let service = MockMovieService()
    private let router = SpyMovieListRouter()
    private let action = Genre(id: 28, name: "Action")

    private func makeSUT() -> MovieListPresenter {
        MovieListPresenter(genre: action,
                           interactor: MovieListInteractor(service: service),
                           router: router)
    }

    private func loadedRows(_ sut: MovieListPresenter) -> [MovieRowDisplayModel] {
        if case .loaded(let rows) = sut.state { return rows }
        return []
    }

    // MARK: - Tests

    @Test("Requests the first page of the selected genre")
    func requestsGenreFirstPage() async {
        service.discoverResult = .success(.stub([.stub()]))
        let sut = makeSUT()

        await sut.onAppear()

        #expect(service.discoverCalls.count == 1)
        #expect(service.discoverCalls.first?.genreId == 28)
        #expect(service.discoverCalls.first?.page == 1)
    }

    @Test("Formats a movie into a display row")
    func mapsMovieToRow() async {
        service.discoverResult = .success(.stub([
            .stub(id: 550, title: "Fight Club", posterPath: "/fc.jpg",
                  releaseDate: "1999-10-15", voteAverage: 8.438)
        ]))
        let sut = makeSUT()

        await sut.onAppear()

        #expect(sut.state == .loaded([
            MovieRowDisplayModel(id: 550,
                                 title: "Fight Club",
                                 year: "1999",
                                 rating: "8.4",
                                 posterURL: URL(string: "https://image.tmdb.org/t/p/w342/fc.jpg"))
        ]))
    }

    @Test("Missing or unusable data shows placeholders")
    func missingDataUsesPlaceholders() async throws {
        service.discoverResult = .success(.stub([
            .stub(id: 1, posterPath: nil, releaseDate: nil, voteAverage: nil),
            .stub(id: 2, posterPath: "", releaseDate: "", voteAverage: 0),
        ]))
        let sut = makeSUT()

        await sut.onAppear()

        let rows = loadedRows(sut)
        try #require(rows.count == 2)
        for row in rows {
            #expect(row.year == "–")
            #expect(row.rating == "–")
            #expect(row.posterURL == nil)
        }
    }

    @Test("Selecting a row passes the full movie to the router")
    func selectPassesFullMovie() async throws {
        let fightClub = Movie.stub(id: 550, title: "Fight Club")
        service.discoverResult = .success(.stub([.stub(id: 1), fightClub]))
        let sut = makeSUT()
        await sut.onAppear()

        let row = try #require(loadedRows(sut).first { $0.id == 550 })
        sut.didSelect(row)

        #expect(router.navigatedMovies == [fightClub])
    }

    @Test("Retry after a failed first page loads the movies")
    func retryAfterFailure() async {
        service.discoverResult = .failure(APIError.noInternet)
        let sut = makeSUT()
        await sut.onAppear()
        #expect(sut.state == .error(APIError.noInternet.userMessage))

        service.discoverResult = .success(.stub([.stub()]))
        await sut.didTapRetry()

        #expect(loadedRows(sut).count == 1)
        #expect(service.discoverCalls.map(\.page) == [1, 1])
    }
}
