//
//  MovieDetailPresenter.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation
import Observation

/// Loading state of the movie detail section.
enum SectionStatus: Equatable {
    case idle
    case loading
    case loaded
    case failed(String)
}

/// Everything the trailer header can show.
enum TrailerState: Equatable {
    case idle
    case checking
    case loadingPlayer(Video)
    case playing(Video)
    case unavailable
    case blocked(Video)
    case failed
}

@MainActor
@Observable
final class MovieDetailPresenter {
    private(set) var header: MovieDetailDisplayModel
    private(set) var detailStatus: SectionStatus = .idle
    private(set) var isNotFound = false
    private(set) var trailer: TrailerState = .idle
    private(set) var expandedReviewIDs: Set<String> = []

    var reviews: ViewState<[ReviewRowDisplayModel]> { reviewsPaginator.state }
    var reviewsFooter: FooterState { reviewsPaginator.footer }

    private let movieId: Int
    private let interactor: MovieDetailInteractorProtocol
    private let router: MovieDetailRouterProtocol
    private let reviewsPaginator: Paginator<ReviewRowDisplayModel>

    init(movie: Movie, interactor: MovieDetailInteractorProtocol, router: MovieDetailRouterProtocol) {
        let movieId = movie.id
        self.movieId = movieId
        self.header = MovieDetailDisplayModel(movie)
        self.interactor = interactor
        self.router = router
        self.reviewsPaginator = Paginator { [interactor] page in
            try await interactor.fetchReviews(movieId: movieId, page: page)
                .map(ReviewRowDisplayModel.init)
        }
    }

    // MARK: - Lifecycle

    /// Loads the three sections in parallel. Each updates as soon as its own request finishes.
    func onAppear() async {
        async let detail: Void = loadDetailIfNeeded()
        async let trailer: Void = loadTrailerIfNeeded()
        async let reviews: Void = reviewsPaginator.loadFirstPageIfNeeded()
        _ = await (detail, trailer, reviews)
    }

    // MARK: - Trailer events

    func playerDidBecomeReady() {
        guard case .loadingPlayer(let video) = trailer else { return }
        trailer = .playing(video)
    }

    func playerDidFail(code: Int) {
        switch trailer {
        case .loadingPlayer(let video), .playing(let video):
            trailer = .blocked(video)
        default:
            break
        }
    }

    func didTapWatchOnYouTube() {
        guard case .blocked(let video) = trailer, let url = video.youtubeWatchURL else { return }
        router.openExternally(url)
    }

    func didTapRetryTrailer() async {
        await loadTrailer()
    }

    // MARK: - Detail events

    func didTapRetryDetail() async {
        await loadDetail()
    }

    // MARK: - Review events

    func didShowReview(_ review: ReviewRowDisplayModel) async {
        await reviewsPaginator.itemDidAppear(review)
    }

    func didTapRetryReviews() async {
        await reviewsPaginator.retry()
    }

    func didTapReadOriginal(_ review: ReviewRowDisplayModel) {
        guard let url = review.originalURL else { return }
        router.openExternally(url)
    }
    
    func isExpanded(_ review: ReviewRowDisplayModel) -> Bool {
        expandedReviewIDs.contains(review.id)
    }

    func didToggleReview(_ review: ReviewRowDisplayModel) {
        if expandedReviewIDs.contains(review.id) {
            expandedReviewIDs.remove(review.id)
        } else {
            expandedReviewIDs.insert(review.id)
        }
    }

    // MARK: - Loading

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

    private func loadTrailerIfNeeded() async {
        guard trailer == .idle else { return }
        await loadTrailer()
    }

    private func loadTrailer() async {
        trailer = .checking
        do {
            let trailers = try await interactor.fetchTrailers(movieId: movieId)
            trailer = trailers.first.map(TrailerState.loadingPlayer) ?? .unavailable
        } catch {
            trailer = APIError.from(error) == .cancelled ? .idle : .failed
        }
    }
}
