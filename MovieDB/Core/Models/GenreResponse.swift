//
//  GenreResponse.swift
//  MovieDB
//
//  Created by Daffashiddiq on 07/12/26.
//

import Foundation

struct GenreResponse: Decodable, Sendable {
    let genres: [Genre]
}
