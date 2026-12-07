//
//  JSONDecoder+TMDB.swift
//  MovieDB
//
//  Created by Daffashiddiq on 07/12/26.
//

import Foundation

extension JSONDecoder {
    static var tmdb: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }
}
