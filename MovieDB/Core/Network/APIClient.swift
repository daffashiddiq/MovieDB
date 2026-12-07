//
//  APIClient.swift
//  MovieDB
//
//  Created by Daffashiddiq on 07/12/26.
//

import Foundation

protocol APIClientProtocol: Sendable {
    func request<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> T
}

final class APIClient: APIClientProtocol {
    private let session: URLSession
    private let config: APIConfig

    init(session: URLSession = .shared, config: APIConfig = .live) {
        self.session = session
        self.config = config
    }

    func request<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> T {
        let request = try endpoint.makeRequest(config: config)

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIError.from(error)
        }

        guard let http = response as? HTTPURLResponse else { throw APIError.unknown }
        switch http.statusCode {
        case 200..<300: break
        case 401:       throw APIError.unauthorized
        case 404:       throw APIError.notFound
        case 429:       throw APIError.rateLimited
        default:        throw APIError.server(statusCode: http.statusCode)
        }

        do {
            let decoder = JSONDecoder.tmdb
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decoding
        }
    }
}
