//
//  Video.swift
//  MovieDB
//
//  Created by Daffashiddiq on 07/12/26.
//

import Foundation

struct Video: Decodable, Identifiable, Hashable, Sendable {
    let id: String
    let key: String               // YouTube video id
    let name: String
    let site: String              // "YouTube", "Vimeo"
    let type: String              // "Trailer", "Teaser", "Clip", "Featurette"…
    let official: Bool?
    let publishedAt: String?

    var youtubeEmbedURL: URL? { URL(string: "https://www.youtube.com/embed/\(key)?playsinline=1") }
    var youtubeWatchURL: URL? { URL(string: "https://www.youtube.com/watch?v=\(key)") }
}
