//
//  SpyMovieDetailRouter.swift
//  MovieDBTests
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation
@testable import MovieDB

@MainActor
final class SpyMovieDetailRouter: MovieDetailRouterProtocol {
    private(set) var openedURLs: [URL] = []

    func openExternally(_ url: URL) {
        openedURLs.append(url)
    }
}
