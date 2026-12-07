//
//  VideoResponse.swift
//  MovieDB
//
//  Created by Daffashiddiq on 07/12/26.
//

import Foundation

struct VideoResponse: Decodable, Sendable {
    let id: Int
    let results: [Video]
}
