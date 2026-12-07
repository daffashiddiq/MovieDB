//
//  MovieListContracts.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation

protocol MovieListInteractorProtocol: Sendable {
    func fetchMovies(genreId: Int, page: Int) async throws -> PagedResponse<Movie>
}

@MainActor
protocol MovieListRouterProtocol: AnyObject {
    func navigateToDetail(for movie: Movie)
}
