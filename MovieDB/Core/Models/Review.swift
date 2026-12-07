//
//  Review.swift
//  MovieDB
//
//  Created by Daffashiddiq on 07/12/26.
//

import Foundation

struct Review: Decodable, Identifiable, Hashable, Sendable {
    let id: String                // TMDB review ids are strings
    let author: String
    let authorDetails: AuthorDetails?
    let content: String           // can be very long and contain markdown/HTML-ish text
    let createdAt: String?
    let url: String?
}
