//
//  AuthorDetails.swift
//  MovieDB
//
//  Created by Daffashiddiq on 07/12/26.
//

import Foundation

struct AuthorDetails: Decodable, Hashable, Sendable {
    let name: String?
    let username: String?
    let avatarPath: String?
    let rating: Double?
}
