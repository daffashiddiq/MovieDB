//
//  Movie.swift
//  MovieDB
//
//  Created by Daffashiddiq on 07/12/26.
//

import Foundation

struct Movie: Decodable, Identifiable, Hashable, Sendable {
    let id: Int
    let title: String
    let overview: String?
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String?
    let voteAverage: Double?
    let voteCount: Int?
    let genreIds: [Int]?
}
