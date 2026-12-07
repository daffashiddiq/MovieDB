//
//  Genre.swift
//  MovieDB
//
//  Created by Daffashiddiq on 07/12/26.
//

import Foundation

struct Genre: Decodable, Identifiable, Hashable, Sendable {
    let id: Int
    let name: String
}
