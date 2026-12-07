//
//  TMDBImage.swift
//  MovieDB
//
//  Created by Daffashiddiq on 07/12/26.
//

import Foundation

enum TMDBImage {
    enum Size: String { case w185, w342, w500, w780, original }

    static func url(_ path: String?, size: Size) -> URL? {
        guard let path, !path.isEmpty else { return nil }
        if path.hasPrefix("/http") {                      // Gravatar quirk
            return URL(string: String(path.dropFirst()))
        }
        return URL(string: "https://image.tmdb.org/t/p/\(size.rawValue)\(path)")
    }
}
