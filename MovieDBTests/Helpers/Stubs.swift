//
//  Stubs.swift
//  MovieDBTests
//
//  Created by Daffashiddiq on 08/12/26.
//

@testable import MovieDB

extension Movie {
    static func stub(
        id: Int = 1,
        title: String = "Movie",
        overview: String? = "Overview",
        posterPath: String? = "/poster.jpg",
        releaseDate: String? = "2024-05-01",
        voteAverage: Double? = 7.5
    ) -> Movie {
        Movie(id: id,
              title: title,
              overview: overview,
              posterPath: posterPath,
              backdropPath: nil,
              releaseDate: releaseDate,
              voteAverage: voteAverage,
              voteCount: 100,
              genreIds: [28])
    }
}

extension PagedResponse {
    static func stub(_ results: [T], page: Int = 1, totalPages: Int = 1) -> PagedResponse<T> {
        PagedResponse(page: page, results: results, totalPages: totalPages, totalResults: results.count)
    }
}
