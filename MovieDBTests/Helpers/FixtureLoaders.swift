//
//  FixtureLoaders.swift
//  MovieDBTests
//
//  Created by Daffashiddiq on 07/12/26.
//

import Foundation
@testable import MovieDB

final class BundleToken {}

enum FixtureError: Error { case notFound(String) }

func loadFixture(_ name: String) throws -> Data {
    guard let url = Bundle(for: BundleToken.self).url(forResource: name, withExtension: "json") else {
        throw FixtureError.notFound(name)
    }
    return try Data(contentsOf: url)
}

func decodeFixture<T: Decodable>(_ type: T.Type, from name: String) throws -> T {
    try JSONDecoder.tmdb.decode(T.self, from: loadFixture(name))
}
