//
//  APIConfig.swift
//  MovieDB
//
//  Created by Daffashiddiq on 07/12/26.
//

import Foundation

struct APIConfig: Sendable {
    let baseURL: URL
    let token: String

    static let live:  APIConfig = {
        let token = Bundle.main.object(forInfoDictionaryKey: "TMDB_TOKEN") as? String ?? ""
        assert(!token.isEmpty && token != "your_token_here",
                   "Missing TMDB_TOKEN. Copy Secrets.example.xcconfig to Secrets.xcconfig and add your token.")
        
        return APIConfig(baseURL: URL(string: "https://api.themoviedb.org/3")!, token: token)
    }()
}
