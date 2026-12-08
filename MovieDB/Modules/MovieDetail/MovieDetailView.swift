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
                content
            }
        }
        .task { await presenter.onAppear() }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                DetailHeader(model: presenter.header)

                VStack(alignment: .leading, spacing: 20) {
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

                    TrailerButton(state: presenter.trailer,
                                  onPlay: presenter.didTapWatchTrailer,
                                  onRetry: { Task { await presenter.didTapRetryTrailers() } })

                    ReviewsPreview(state: presenter.reviews,
                                   onSeeAll: presenter.didTapSeeAllReviews,
                                   onRetry: { Task { await presenter.didTapRetryReviews() } })
                }
                .padding(.horizontal)
            }
            .padding(.bottom, 24)
        }
    }
}

// MARK: - Header

private struct DetailHeader: View {
    let model: MovieDetailDisplayModel

    var body: some View {
        Color.clear
            .aspectRatio(16 / 9, contentMode: .fit)
            .overlay {
                if let url = model.backdropURL {
                    KFImage(url)
                        .placeholder { PosterPlaceholder() }
                        .resizable()
                        .scaledToFill()
                } else {
                    PosterPlaceholder()
                }
            }
            .overlay {
                LinearGradient(colors: [.clear, .black.opacity(0.85)],
                               startPoint: .center, endPoint: .bottom)
            }
            .overlay(alignment: .bottomLeading) {
                HStack(alignment: .bottom, spacing: 12) {
                    poster
                    VStack(alignment: .leading, spacing: 4) {
                        Text(model.title)
                            .font(.title2.bold())
                            .lineLimit(3)
                        Text(model.metaLine)
                            .font(.subheadline)
                            .opacity(0.85)
                        if let rating = model.rating {
                            Text(rating)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.yellow)
                        }
                    }
                    .foregroundStyle(.white)
                }
                .padding()
            }
            .clipped()
    }

    private var poster: some View {
        Color.clear
            .frame(width: 90)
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
            .shadow(radius: 6)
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

// MARK: - Trailer

private struct TrailerButton: View {
    let state: TrailerAvailability
    let onPlay: () -> Void
    let onRetry: () -> Void

    var body: some View {
        Group {
            switch state {
            case .idle, .checking:
                Button {} label: {
                    HStack(spacing: 8) {
                        ProgressView()
                        Text("Checking for trailer…")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .disabled(true)

            case .available:
                Button(action: onPlay) {
                    Label("Watch Trailer", systemImage: "play.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)

            case .unavailable:
                Button {} label: {
                    Label("Trailer unavailable", systemImage: "play.slash")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .disabled(true)

            case .failed:
                Button(action: onRetry) {
                    Label("Couldn't check for trailers. Retry", systemImage: "arrow.clockwise")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
        .controlSize(.large)
    }
}

// MARK: - Reviews

private struct ReviewsPreview: View {
    let state: ViewState<ReviewPreviewSection>
    let onSeeAll: () -> Void
    let onRetry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Reviews")
                    .font(.title3.bold())
                Spacer()
                if case .loaded(let section) = state {
                    Button("See all (\(section.totalCount))", action: onSeeAll)
                        .font(.subheadline.weight(.semibold))
                }
            }

            switch state {
            case .idle, .loading:
                ProgressView()
                    .frame(maxWidth: .infinity)
            case .empty:
                Text("No reviews yet.")
                    .foregroundStyle(.secondary)
            case .error(let message):
                InlineErrorBanner(message: message, onRetry: onRetry)
            case .loaded(let section):
                ForEach(section.rows) { review in
                    ReviewCard(review: review, lineLimit: 4)
                }
            }
        }
    }
}
