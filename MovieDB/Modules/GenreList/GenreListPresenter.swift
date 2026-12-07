//
//  GenreListPresenter.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class GenreListPresenter {
    private(set) var state: ViewState<[Genre]> = .idle

    private let interactor: GenreListInteractorProtocol
    private let router: GenreListRouterProtocol

    init(interactor: GenreListInteractorProtocol, router: GenreListRouterProtocol) {
        self.interactor = interactor
        self.router = router
    }

    // MARK: - View events

    func onAppear() async {
        guard case .idle = state else { return }
        await load()
    }

    func didTapRetry() async {
        await load()
    }

    func didSelect(_ genre: Genre) {
        router.navigateToMovies(for: genre)
    }

    // MARK: - Loading

    private func load() async {
        state = .loading
        do {
            let genres = try await interactor.fetchGenres()
            state = genres.isEmpty ? .empty : .loaded(genres)
        } catch {
            let apiError = APIError.from(error)
            state = apiError == .cancelled ? .idle : .error(apiError.userMessage)
        }
    }
}
