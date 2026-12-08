//
//  MovieDetailPresenter.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation
import Observation

enum SectionStatus: Equatable {
    case idle
    case loading
    case loaded
    case failed(String)
}

enum TrailerAvailability: Equatable {
    case idle
    case checking
    case available
    case unavailable
    case failed
}

@MainActor
@Observable
final class MovieDetailPresenter {
    private(set) var header: MovieDetailDisplayModel
    private(set) var detailStatus: SectionStatus = .idle
    private(set) var isNotFound = false
    private(set) var trailer: TrailerAvailability = .idle
    private(set) var reviews: ViewState<ReviewPreviewSection> = .idle

    private let movieId: Int
    private let interactor: MovieDetailInteractorProtocol
    private let router: MovieDetailRouterProtocol
    private let reviewPreviewLimit = 3
    @ObservationIgnored private var trailers: [Video] = []

    init(movie: Movie, interactor: MovieDetailInteractorProtocol, router: MovieDetailRouterProtocol) {
        self.movieId = movie.id
        self.header = MovieDetailDisplayModel(movie)
        self.interactor = interactor
        self.router = router
    }

    // MARK: - Lifecycle

    func onAppear() async {
        async let detail: Void = loadDetailIfNeeded()
        async let trailers: Void = loadTrailersIfNeeded()
        async let reviews: Void = loadReviewsIfNeeded()
        _ = await (detail, trailers, reviews)
    }

    // MARK: - User events

    func didTapWatchTrailer() {
        guard trailer == .available else { return }
        router.presentTrailer(trailers, movieTitle: header.title)
    }

    func didTapSeeAllReviews() {
        router.navigateToReviews(movieId: movieId, movieTitle: header.title)
    }

    func didTapRetryDetail() async { await loadDetail() }
    func didTapRetryTrailers() async { await loadTrailers() }
    func didTapRetryReviews() async { await loadReviews() }

    // MARK: - Detail

    private func loadDetailIfNeeded() async {
        guard detailStatus == .idle else { return }
        await loadDetail()
    }

    private func loadDetail() async {
        detailStatus = .loading
        do {
            let detail = try await interactor.fetchDetail(id: movieId)
            header = MovieDetailDisplayModel(detail)
            detailStatus = .loaded
        } catch {
            let apiError = APIError.from(error)
            switch apiError {
            case .cancelled:
                detailStatus = .idle
            case .notFound:
                isNotFound = true
                detailStatus = .failed(apiError.userMessage)
            default:
                detailStatus = .failed(apiError.userMessage)
            }
        }
    }

    // MARK: - Trailers

    private func loadTrailersIfNeeded() async {
        guard trailer == .idle else { return }
        await loadTrailers()
    }

    private func loadTrailers() async {
        trailer = .checking
        do {
            trailers = try await interactor.fetchTrailers(movieId: movieId)
            trailer = trailers.isEmpty ? .unavailable : .available
        } catch {
            trailer = APIError.from(error) == .cancelled ? .idle : .failed
        }
    }

    // MARK: - Reviews

    private func loadReviewsIfNeeded() async {
        guard case .idle = reviews else { return }
        await loadReviews()
    }

    private func loadReviews() async {
        reviews = .loading
        do {
            let page = try await interactor.fetchReviewPreview(movieId: movieId)
            let rows = page.results.prefix(reviewPreviewLimit).map(ReviewRowDisplayModel.init)
            reviews = rows.isEmpty
                ? .empty
                : .loaded(ReviewPreviewSection(rows: Array(rows), totalCount: page.totalResults))
        } catch {
            let apiError = APIError.from(error)
            reviews = apiError == .cancelled ? .idle : .error(apiError.userMessage)
        }
    }
}
