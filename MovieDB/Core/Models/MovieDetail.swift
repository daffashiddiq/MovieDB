//
//  MovieDetail.swift
//  MovieDB
//
//  Created by Daffashiddiq on 07/12/26.
//

import Foundation

struct MovieDetail: Decodable, Identifiable, Sendable {
    let id: Int
    let title: String
    let tagline: String?
    let overview: String?
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String?
    let runtime: Int?             // minutes; can be null or 0
    let voteAverage: Double?
    let voteCount: Int?
    let genres: [Genre]?
    let status: String?           // "Released", "Post Production"…
}
