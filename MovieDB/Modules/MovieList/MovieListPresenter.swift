//
//  MovieListPresenter.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class MovieListPresenter {
    var state: ViewState<[MovieRowDisplayModel]> { paginator.state }
    var footer: FooterState { paginator.footer }

    private let paginator: Paginator<MovieRowDisplayModel>
    private let movies: MovieLookup
    private let router: MovieListRouterProtocol

    init(genre: Genre, interactor: MovieListInteractorProtocol, router: MovieListRouterProtocol) {
        let movies = MovieLookup()
        self.movies = movies
        self.router = router
        self.paginator = Paginator { [interactor] page in
            let response = try await interactor.fetchMovies(genreId: genre.id, page: page)
            movies.store(response.results)
            return response.map(MovieRowDisplayModel.init)
        }
    }

    // MARK: - View events

    func onAppear() async {
        await paginator.loadFirstPageIfNeeded()
    }

    func didShow(_ row: MovieRowDisplayModel) async {
        await paginator.itemDidAppear(row)
    }

    func didTapRetry() async {
        await paginator.retry()
    }

    func refresh() async {
        await paginator.refresh()
    }

    func didSelect(_ row: MovieRowDisplayModel) {
        guard let movie = movies.movie(id: row.id) else { return }
        router.navigateToDetail(for: movie)
    }
}

// MARK: - Movie lookup

/// Remembers the full `Movie` behind each row, so selection can pass it to the router.
@MainActor
private final class MovieLookup {
    private var moviesByID: [Int: Movie] = [:]

    func store(_ newMovies: [Movie]) {
        for movie in newMovies {
            moviesByID[movie.id] = movie
        }
    }

    func movie(id: Int) -> Movie? {
        moviesByID[id]
    }
}
