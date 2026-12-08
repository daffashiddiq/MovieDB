//
//  MovieDetailDisplayModel.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation

struct MovieDetailDisplayModel: Equatable {
    let title: String
    let tagline: String?
    let overview: String
    let metaLine: String
    let rating: String?
    let genres: [String]
    let posterURL: URL?
    let backdropURL: URL?
}

extension MovieDetailDisplayModel {

    init(_ movie: Movie) {
        title = movie.title
        tagline = nil
        overview = Self.overviewText(movie.overview)
        metaLine = Self.metaLine(releaseDate: movie.releaseDate, runtime: nil)
        rating = Self.rating(average: movie.voteAverage, count: movie.voteCount)
        genres = []
        posterURL = TMDBImage.url(movie.posterPath, size: .w342)
        backdropURL = TMDBImage.url(movie.backdropPath, size: .w780)
    }

    init(_ detail: MovieDetail) {
        title = detail.title
        tagline = detail.tagline.flatMap { $0.isEmpty ? nil : $0 }
        overview = Self.overviewText(detail.overview)
        metaLine = Self.metaLine(releaseDate: detail.releaseDate, runtime: detail.runtime)
        rating = Self.rating(average: detail.voteAverage, count: detail.voteCount)
        genres = detail.genres?.map(\.name) ?? []
        posterURL = TMDBImage.url(detail.posterPath, size: .w342)
        backdropURL = TMDBImage.url(detail.backdropPath, size: .w780)
    }

    // MARK: - Formatting

    private static func overviewText(_ overview: String?) -> String {
        guard let overview, !overview.isEmpty else { return "No overview available." }
        return overview
    }

    private static func metaLine(releaseDate: String?, runtime: Int?) -> String {
        var parts: [String] = []
        if let releaseDate, releaseDate.count >= 4 {
            parts.append(String(releaseDate.prefix(4)))
        }
        if let runtime, runtime > 0 {
            let hours = runtime / 60
            let minutes = runtime % 60
            parts.append(hours > 0 ? "\(hours)h \(minutes)m" : "\(minutes)m")
        }
        return parts.isEmpty ? "–" : parts.joined(separator: " · ")
    }

    private static func rating(average: Double?, count: Int?) -> String? {
        guard let average, let count, count > 0 else { return nil }
        return "★ \(String(format: "%.1f", average)) (\(count.formatted()))"
    }
}

struct ReviewPreviewSection: Equatable {
    let rows: [ReviewRowDisplayModel]
    let totalCount: Int
}
