//
//  MovieListInteractor.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation

final class MovieListInteractor: MovieListInteractorProtocol {
    private let service: MovieServiceProtocol

    init(service: MovieServiceProtocol) {
        self.service = service
    }

    func fetchMovies(genreId: Int, page: Int) async throws -> PagedResponse<Movie> {
        try await service.discoverMovies(genreId: genreId, page: page)
    }
}
