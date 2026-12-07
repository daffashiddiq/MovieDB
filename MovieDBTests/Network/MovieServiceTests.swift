//
//  MovieServiceTests.swift
//  MovieDBTests
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation
import Testing
@testable import MovieDB

@Suite("MovieService")
struct MovieServiceTests {

    @Test("Trailers keep only YouTube trailers, official first")
    func trailersFilteredAndSorted() async throws {
        let mock = MockAPIClient()
        mock.data = Data(#"""
        {
          "id": 1,
          "results": [
            { "id": "a", "key": "fan",      "name": "Fan trailer",      "site": "YouTube", "type": "Trailer", "official": false },
            { "id": "b", "key": "teaser",   "name": "Teaser",           "site": "YouTube", "type": "Teaser",  "official": true  },
            { "id": "c", "key": "vimeo",    "name": "Vimeo trailer",    "site": "Vimeo",   "type": "Trailer", "official": true  },
            { "id": "d", "key": "official", "name": "Official trailer", "site": "YouTube", "type": "Trailer", "official": true  }
          ]
        }
        """#.utf8)

        let trailers = try await MovieService(client: mock).trailers(movieId: 1)

        #expect(trailers.map(\.key) == ["official", "fan"])
    }

    @Test("Missing 'official' is treated as unofficial")
    func missingOfficialFlag() async throws {
        let mock = MockAPIClient()
        mock.data = Data(#"""
        {
          "id": 1,
          "results": [
            { "id": "a", "key": "unknown",  "name": "No flag",  "site": "YouTube", "type": "Trailer" },
            { "id": "b", "key": "official", "name": "Official", "site": "YouTube", "type": "Trailer", "official": true }
          ]
        }
        """#.utf8)

        let trailers = try await MovieService(client: mock).trailers(movieId: 1)

        #expect(trailers.map(\.key) == ["official", "unknown"])
    }

    @Test("Errors from the client pass through unchanged")
    func errorPassthrough() async {
        let mock = MockAPIClient()
        mock.error = APIError.notFound

        await #expect(throws: APIError.notFound) {
            _ = try await MovieService(client: mock).fetchGenres()
        }
    }
}
