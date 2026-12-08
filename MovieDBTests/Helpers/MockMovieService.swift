//
//  MockMovieService.swift
//  MovieDBTests
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation
@testable import MovieDB

@MainActor
final class MockMovieService: MovieServiceProtocol {
    var genresResult: Result<[Genre], Error> = .failure(APIError.unknown)
    var discoverResult: Result<PagedResponse<Movie>, Error> = .failure(APIError.unknown)
    var detailResult: Result<MovieDetail, Error> = .failure(APIError.unknown)
    var reviewsResult: Result<PagedResponse<Review>, Error> = .failure(APIError.unknown)
    var trailersResult: Result<[Video], Error> = .failure(APIError.unknown)

    private(set) var fetchGenresCallCount = 0
    private(set) var detailCallCount = 0
    private(set) var trailersCallCount = 0
    private(set) var discoverCalls: [(genreId: Int, page: Int)] = []
    private(set) var reviewsCalls: [(movieId: Int, page: Int)] = []

    nonisolated func fetchGenres() async throws -> [Genre] {
        try await MainActor.run {
            fetchGenresCallCount += 1
            return try genresResult.get()
        }
    }

    nonisolated func discoverMovies(genreId: Int, page: Int) async throws -> PagedResponse<Movie> {
        try await MainActor.run {
            discoverCalls.append((genreId, page))
            return try discoverResult.get()
        }
    }

    nonisolated func movieDetail(id: Int) async throws -> MovieDetail {
        try await MainActor.run {
            detailCallCount += 1
            return try detailResult.get()
        }
    }

    nonisolated func reviews(movieId: Int, page: Int) async throws -> PagedResponse<Review> {
        try await MainActor.run {
            reviewsCalls.append((movieId, page))
            return try reviewsResult.get()
        }
    }

    nonisolated func trailers(movieId: Int) async throws -> [Video] {
        try await MainActor.run {
            trailersCallCount += 1
            return try trailersResult.get()
        }
    }
}
