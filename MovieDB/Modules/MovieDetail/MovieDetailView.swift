//
//  MovieDetailView.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import Kingfisher
import SwiftUI

struct MovieDetailView: View {
    let presenter: MovieDetailPresenter

    var body: some View {
        Group {
            if presenter.isNotFound {
                ContentUnavailableView("Movie not found",
                                       systemImage: "film.stack",
                                       description: Text("This movie may have been removed."))
            } else {
                VStack(spacing: 0) {
                    TrailerHeader(
                        backdropURL: presenter.header.backdropURL,
                        state: presenter.trailer,
                        onReady: { presenter.playerDidBecomeReady() },
                        onError: { code in presenter.playerDidFail(code: code) },
                        onWatchOnYouTube: { presenter.didTapWatchOnYouTube() },
                        onRetry: { Task { await presenter.didTapRetryTrailer() } }
                    )
                    content
                }
            }
        }
        .task { await presenter.onAppear() }
    }

    private var content: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 20) {
                MovieInfo(model: presenter.header)

                if case .failed(let message) = presenter.detailStatus {
                    InlineErrorBanner(message: message) {
                        Task { await presenter.didTapRetryDetail() }
                    }
                }

                if !presenter.header.genres.isEmpty {
                    GenreChips(genres: presenter.header.genres)
                }

                if let tagline = presenter.header.tagline {
                    Text(tagline)
                        .font(.callout.italic())
                        .foregroundStyle(.secondary)
                }

                Text(presenter.header.overview)

                Text("Reviews")
                    .font(.title3.bold())
                    .padding(.top, 8)

                reviews
            }
            .padding()
        }
    }

    @ViewBuilder
    private var reviews: some View {
        switch presenter.reviews {
        case .idle, .loading:
            ProgressView()
                .frame(maxWidth: .infinity)

        case .empty:
            Text("No reviews yet.")
                .foregroundStyle(.secondary)

        case .error(let message):
            InlineErrorBanner(message: message) {
                Task { await presenter.didTapRetryReviews() }
            }

        case .loaded(let reviews):
            ForEach(reviews) { review in
                ReviewCard(
                    review: review,
                    isExpanded: presenter.isExpanded(review),
                    onToggleExpand: {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            presenter.didToggleReview(review)
                        }
                    },
                    onReadOriginal: review.originalURL == nil ? nil : { presenter.didTapReadOriginal(review) }
                )
                .onAppear {
                    Task { await presenter.didShowReview(review) }
                }
            }

            FooterView(state: presenter.reviewsFooter, endText: "That's all the reviews") {
                Task { await presenter.didTapRetryReviews() }
            }
        }
    }
}

// MARK: - Trailer header

private struct TrailerHeader: View {
    let backdropURL: URL?
    let state: TrailerState
    let onReady: () -> Void
    let onError: (Int) -> Void
    let onWatchOnYouTube: () -> Void
    let onRetry: () -> Void

    var body: some View {
        Color.black
            .aspectRatio(16 / 9, contentMode: .fit)
            .overlay { backdrop }
            .overlay { player }
            .overlay { status }
            .clipped()
    }

    private var isPlaying: Bool {
        if case .playing = state { return true }
        return false
    }

    @ViewBuilder
    private var backdrop: some View {
        if let backdropURL {
            KFImage(backdropURL)
                .placeholder { PosterPlaceholder() }
                .resizable()
                .scaledToFill()
        } else {
            PosterPlaceholder()
        }
    }

    /// One branch for both states, so the web view keeps its identity
    /// (and keeps playing) when the state moves from loading to playing.
    @ViewBuilder
    private var player: some View {
        switch state {
        case .loadingPlayer(let video), .playing(let video):
            YouTubePlayerView(videoKey: video.key, onReady: onReady, onError: onError)
                .opacity(isPlaying ? 1 : 0)
                .animation(.easeIn(duration: 0.3), value: isPlaying)
        default:
            EmptyView()
        }
    }

    @ViewBuilder
    private var status: some View {
        switch state {
        case .idle, .checking, .loadingPlayer:
            ProgressView()
                .tint(.white)

        case .playing:
            EmptyView()

        case .unavailable:
            Label("No trailer available", systemImage: "play.slash")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(.black.opacity(0.6), in: Capsule())

        case .blocked:
            Button(action: onWatchOnYouTube) {
                Label("Watch on YouTube", systemImage: "play.rectangle.fill")
            }
            .buttonStyle(.borderedProminent)
            .tint(.red)

        case .failed:
            Button(action: onRetry) {
                Label("Retry trailer", systemImage: "arrow.clockwise")
            }
            .buttonStyle(.borderedProminent)
        }
    }
}

// MARK: - Movie info

private struct MovieInfo: View {
    let model: MovieDetailDisplayModel

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Color.clear
                .frame(width: 100)
                .aspectRatio(2 / 3, contentMode: .fit)
                .overlay {
                    if let url = model.posterURL {
                        KFImage(url)
                            .placeholder { PosterPlaceholder() }
                            .resizable()
                            .scaledToFill()
                    } else {
                        PosterPlaceholder()
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 6) {
                Text(model.title)
                    .font(.title2.bold())
                Text(model.metaLine)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if let rating = model.rating {
                    Text(rating)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.orange)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Genres

private struct GenreChips: View {
    let genres: [String]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(genres, id: \.self) { genre in
                    Text(genre)
                        .font(.caption.weight(.medium))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.quaternary, in: Capsule())
                }
            }
        }
    }
}
