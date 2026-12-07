//
//  GenreListContracts.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation

protocol GenreListInteractorProtocol: Sendable {
    func fetchGenres() async throws -> [Genre]
}

@MainActor
protocol GenreListRouterProtocol: AnyObject {
    func navigateToMovies(for genre: Genre)
}
