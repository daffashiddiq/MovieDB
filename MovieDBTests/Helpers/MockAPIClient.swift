//
//  MockAPIClient.swift
//  MovieDBTests
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation
@testable import MovieDB

final class MockAPIClient: APIClientProtocol, @unchecked Sendable {
    var data = Data()
    var error: Error?

    func request<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> T {
        if let error { throw error }
        return try JSONDecoder.tmdb.decode(T.self, from: data)
    }
}
