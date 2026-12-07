//
//  APIClientTests.swift
//  MovieDBTests
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation
import Testing
@testable import MovieDB

@Suite("APIClient", .serialized)
struct APIClientTests {

    // MARK: - Helpers

    private func makeSUT() -> APIClient {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return APIClient(
            session: URLSession(configuration: configuration),
            config: APIConfig(baseURL: URL(string: "https://example.com/3")!, token: "test-token")
        )
    }

    private func stub(status: Int, data: Data = Data()) {
        StubURLProtocol.handler = { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: status,
                                           httpVersion: nil, headerFields: nil)!
            return (response, data)
        }
    }

    // MARK: - Tests

    @Test("200 response decodes and sends the bearer token")
    func success() async throws {
        let fixture = try loadFixture("genres")
        StubURLProtocol.handler = { request in
            #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer test-token")
            let response = HTTPURLResponse(url: request.url!, statusCode: 200,
                                           httpVersion: nil, headerFields: nil)!
            return (response, fixture)
        }

        let response: GenreResponse = try await makeSUT().request(.genres)

        #expect(!response.genres.isEmpty)
    }

    @Test("HTTP status codes map to APIError", arguments: [
        (401, APIError.unauthorized),
        (404, APIError.notFound),
        (429, APIError.rateLimited),
        (500, APIError.server(statusCode: 500)),
        (503, APIError.server(statusCode: 503)),
    ])
    func statusMapping(status: Int, expected: APIError) async {
        stub(status: status)

        await #expect(throws: expected) {
            let _: GenreResponse = try await makeSUT().request(.genres)
        }
    }

    @Test("Invalid JSON throws a decoding error")
    func brokenJSON() async {
        stub(status: 200, data: Data("not json".utf8))

        await #expect(throws: APIError.decoding) {
            let _: GenreResponse = try await makeSUT().request(.genres)
        }
    }

    @Test("No connection maps to noInternet")
    func noInternet() async {
        StubURLProtocol.handler = { _ in throw URLError(.notConnectedToInternet) }

        await #expect(throws: APIError.noInternet) {
            let _: GenreResponse = try await makeSUT().request(.genres)
        }
    }
}
