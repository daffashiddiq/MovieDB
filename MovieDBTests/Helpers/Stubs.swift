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

extension MovieDetail {
    static func stub(
        id: Int = 550,
        title: String = "Fight Club",
        overview: String? = "An insomniac office worker…",
        runtime: Int? = 139,
        voteCount: Int? = 100,
        genres: [Genre]? = [Genre(id: 18, name: "Drama")]
    ) -> MovieDetail {
        MovieDetail(id: id,
                    title: title,
                    tagline: "Mischief. Mayhem. Soap.",
                    overview: overview,
                    posterPath: "/poster.jpg",
                    backdropPath: "/backdrop.jpg",
                    releaseDate: "1999-10-15",
                    runtime: runtime,
                    voteAverage: 8.4,
                    voteCount: voteCount,
                    genres: genres,
                    status: "Released")
    }
}

extension Review {
    static func stub(
        id: String = "r1",
        author: String = "author",
        name: String? = nil,
        username: String? = nil,
        content: String = "Great film.",
        createdAt: String? = "2019-10-15T12:34:56.789Z"
    ) -> Review {
        Review(id: id,
               author: author,
               authorDetails: AuthorDetails(name: name, username: username, avatarPath: nil, rating: 8),
               content: content,
               createdAt: createdAt,
               url: "https://www.themoviedb.org/review/\(id)")
    }
}

extension Video {
    static func stub(key: String = "abc123") -> Video {
        Video(id: key, key: key, name: "Official Trailer", site: "YouTube",
              type: "Trailer", official: true, publishedAt: nil)
    }
}
