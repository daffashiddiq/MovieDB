//
//  SpyGenreListRouter.swift
//  MovieDBTests
//
//  Created by Daffashiddiq on 08/12/26.
//

@testable import MovieDB

@MainActor
final class SpyGenreListRouter: GenreListRouterProtocol {
    private(set) var navigatedGenres: [Genre] = []

    func navigateToMovies(for genre: Genre) {
        navigatedGenres.append(genre)
    }
}
