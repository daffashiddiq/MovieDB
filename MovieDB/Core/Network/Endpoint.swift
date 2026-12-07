//
//  Endpoint.swift
//  MovieDB
//
//  Created by Daffashiddiq on 07/12/26.
//

import Foundation

enum Endpoint: Sendable {
    case genres
    case discover(genreId: Int, page: Int)
    case movieDetail(id: Int)
    case reviews(movieId: Int, page: Int)
    case videos(movieId: Int)
    
    var path: String {
        switch self {
        case .genres:                   "/genre/movie/list"
        case .discover:                 "/discover/movie"
        case .movieDetail(let id):      "/movie/\(id)"
        case .reviews(let id, _):       "/movie/\(id)/reviews"
        case .videos(let id):           "/movie/\(id)/videos"
        }
    }
    
    var queryItems: [URLQueryItem] {
        var items = [URLQueryItem(name: "language", value: "en-US")]
        switch self {
        case .discover(let genreId, let page):
            items += [
                .init(name: "with_genres", value: "\(genreId)"),
                .init(name: "page", value: "\(page)"),
                .init(name: "sort_by", value: "popularity.desc"),
                .init(name: "include_adult", value: "false")
            ]
        case .reviews(_, let page):
            items.append(.init(name: "page", value: "\(page)"))
        case .genres, .movieDetail, .videos:
            break
        }
        return items
    }
    
    func makeRequest(config: APIConfig) throws -> URLRequest {
        guard var components = URLComponents(url: config.baseURL.appending(path: path),
                                             resolvingAgainstBaseURL: false) else {
            throw APIError.invalidURL
        }
        components.queryItems = queryItems
        guard let url = components.url else { throw APIError.invalidURL }

        var request = URLRequest(url: url, timeoutInterval: 15)
        request.setValue("Bearer \(config.token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        return request
    }
}
