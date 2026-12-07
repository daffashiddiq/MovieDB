//
//  MovieListView.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import Kingfisher
import SwiftUI

struct MovieListView: View {
    let presenter: MovieListPresenter

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 16)]

    var body: some View {
        content
            .task { await presenter.onAppear() }
    }

    @ViewBuilder
    private var content: some View {
        switch presenter.state {
        case .idle, .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)

        case .empty:
            ContentUnavailableView("No movies",
                                   systemImage: "film.stack",
                                   description: Text("There are no movies in this genre yet."))

        case .error(let message):
            ContentUnavailableView {
                Label("Couldn't load movies", systemImage: "wifi.exclamationmark")
            } description: {
                Text(message)
            } actions: {
                Button("Retry") {
                    Task { await presenter.didTapRetry() }
                }
                .buttonStyle(.borderedProminent)
            }

        case .loaded(let movies):
            ScrollView {
                LazyVGrid(columns: columns, spacing: 20) {
                    ForEach(movies) { movie in
                        Button {
                            presenter.didSelect(movie)
                        } label: {
                            MovieCell(movie: movie)
                        }
                        .buttonStyle(.plain)
                        .onAppear {
                            Task { await presenter.didShow(movie) }
                        }
                    }
                }
                .padding(.horizontal)

                FooterView(state: presenter.footer) {
                    Task { await presenter.didTapRetry() }
                }
            }
            .refreshable { await presenter.refresh() }
        }
    }
}

// MARK: - Cell

private struct MovieCell: View {
    let movie: MovieRowDisplayModel

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            poster

            Text(movie.title)
                .font(.subheadline.weight(.semibold))
                .lineLimit(2, reservesSpace: true)

            HStack {
                Text(movie.year)
                Spacer()
                Image(systemName: "star.fill")
                    .foregroundStyle(.yellow)
                Text(movie.rating)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var poster: some View {
        Color.clear
            .aspectRatio(2 / 3, contentMode: .fit)
            .overlay {
                if let url = movie.posterURL {
                    KFImage(url)
                        .placeholder { PosterPlaceholder() }
                        .fade(duration: 0.2)
                        .resizable()
                        .scaledToFill()
                } else {
                    PosterPlaceholder()
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

private struct PosterPlaceholder: View {
    var body: some View {
        Rectangle()
            .fill(.quaternary)
            .overlay {
                Image(systemName: "film")
                    .font(.title)
                    .foregroundStyle(.secondary)
            }
    }
}
