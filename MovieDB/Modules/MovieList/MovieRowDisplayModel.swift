//
//  MovieRowDisplayModel.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation

struct MovieRowDisplayModel: Identifiable, Equatable, Sendable {
    let id: Int
    let title: String
    let year: String
    let rating: String
    let posterURL: URL?
}

extension MovieRowDisplayModel {
    init(_ movie: Movie) {
        id = movie.id
        title = movie.title
        year = Self.year(from: movie.releaseDate)
        rating = Self.rating(from: movie.voteAverage)
        posterURL = TMDBImage.url(movie.posterPath, size: .w342)
    }

    private static func year(from releaseDate: String?) -> String {
        guard let releaseDate, releaseDate.count >= 4 else { return "–" }
        return String(releaseDate.prefix(4))
    }

    private static func rating(from voteAverage: Double?) -> String {
        guard let voteAverage, voteAverage > 0 else { return "–" }
        return String(format: "%.1f", voteAverage)
    }
}
