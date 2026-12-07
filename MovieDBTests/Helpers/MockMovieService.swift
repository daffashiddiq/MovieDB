//
//  MockMovieService.swift
//  MovieDBTests
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation
@testable import MovieDB

final class MockMovieService: MovieServiceProtocol, @unchecked Sendable {
    var genresResult: Result<[Genre], Error> = .failure(APIError.unknown)
    var discoverResult: Result<PagedResponse<Movie>, Error> = .failure(APIError.unknown)
    var detailResult: Result<MovieDetail, Error> = .failure(APIError.unknown)
    var reviewsResult: Result<PagedResponse<Review>, Error> = .failure(APIError.unknown)
    var trailersResult: Result<[Video], Error> = .failure(APIError.unknown)

    private(set) var fetchGenresCallCount = 0
    private(set) var discoverCalls: [(genreId: Int, page: Int)] = []
    private(set) var reviewsCalls: [(movieId: Int, page: Int)] = []

    func fetchGenres() async throws -> [Genre] {
        fetchGenresCallCount += 1
        return try genresResult.get()
    }

    func discoverMovies(genreId: Int, page: Int) async throws -> PagedResponse<Movie> {
        discoverCalls.append((genreId, page))
        return try discoverResult.get()
    }

    func movieDetail(id: Int) async throws -> MovieDetail {
        try detailResult.get()
    }

    func reviews(movieId: Int, page: Int) async throws -> PagedResponse<Review> {
        reviewsCalls.append((movieId, page))
        return try reviewsResult.get()
    }

    func trailers(movieId: Int) async throws -> [Video] {
        try trailersResult.get()
    }
}
