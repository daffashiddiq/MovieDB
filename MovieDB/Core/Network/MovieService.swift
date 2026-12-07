//
//  MovieService.swift
//  MovieDB
//
//  Created by Daffashiddiq on 07/12/26.
//

import Foundation

protocol MovieServiceProtocol: Sendable {
    func fetchGenres() async throws -> [Genre]
    func discoverMovies(genreId: Int, page: Int) async throws -> PagedResponse<Movie>
    func movieDetail(id: Int) async throws -> MovieDetail
    func reviews(movieId: Int, page: Int) async throws -> PagedResponse<Review>
    func trailers(movieId: Int) async throws -> [Video]
}

final class MovieService: MovieServiceProtocol {
    private let client: APIClientProtocol
    init(client: APIClientProtocol = APIClient()) { self.client = client }

    func fetchGenres() async throws -> [Genre] {
        let response: GenreResponse = try await client.request(.genres)
        return response.genres
    }

    func discoverMovies(genreId: Int, page: Int) async throws -> PagedResponse<Movie> {
        try await client.request(.discover(genreId: genreId, page: page))
    }
    
    func movieDetail(id: Int) async throws -> MovieDetail {
        try await client.request(.movieDetail(id: id))
    }
    
    func reviews(movieId: Int, page: Int) async throws -> PagedResponse<Review> {
        try await client.request(.reviews(movieId: movieId, page: page))
    }

    func trailers(movieId: Int) async throws -> [Video] {
        let response: VideoResponse = try await client.request(.videos(movieId: movieId))
        return response.results
            .filter { $0.site == "YouTube" && $0.type == "Trailer" }
            .sorted { ($0.official ?? false) && !($1.official ?? false) }          // official trailers first
    }
}
