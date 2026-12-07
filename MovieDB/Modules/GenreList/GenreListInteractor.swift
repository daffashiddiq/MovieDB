//
//  GenreListInteractor.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation

final class GenreListInteractor: GenreListInteractorProtocol {
    private let service: MovieServiceProtocol

    init(service: MovieServiceProtocol) {
        self.service = service
    }

    func fetchGenres() async throws -> [Genre] {
        try await service.fetchGenres()
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
}
