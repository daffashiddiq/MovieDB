//
//  MovieDetailInteractor.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation

final class MovieDetailInteractor: MovieDetailInteractorProtocol {
    private let service: MovieServiceProtocol

    init(service: MovieServiceProtocol) {
        self.service = service
    }

    func fetchDetail(id: Int) async throws -> MovieDetail {
        try await service.movieDetail(id: id)
    }

    func fetchTrailers(movieId: Int) async throws -> [Video] {
        try await service.trailers(movieId: movieId)
    }

    func fetchReviews(movieId: Int, page: Int) async throws -> PagedResponse<Review> {
        try await service.reviews(movieId: movieId, page: page)
    }
}
