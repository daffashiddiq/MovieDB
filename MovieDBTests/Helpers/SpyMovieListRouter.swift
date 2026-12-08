//
//  SpyMovieListRouter.swift
//  MovieDBTests
//
//  Created by Daffashiddiq on 08/12/26.
//

@testable import MovieDB

@MainActor
final class SpyMovieListRouter: MovieListRouterProtocol {
    private(set) var navigatedMovies: [Movie] = []

    func navigateToDetail(for movie: Movie) {
        navigatedMovies.append(movie)
    }
}
