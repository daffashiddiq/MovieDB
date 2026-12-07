//
//  DecodingTests.swift
//  MovieDBTests
//
//  Created by Daffashiddiq on 07/12/26.
//

import Testing
@testable import MovieDB

@Suite("Model decoding")
struct DecodingTests {
    @Test("Decodes the genre list")
    func genres() throws {
        let response = try decodeFixture(GenreResponse.self, from: "genres")
        #expect(!response.genres.isEmpty)
        #expect(response.genres.contains { $0.name == "Action" })
    }
}
