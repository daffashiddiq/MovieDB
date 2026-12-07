//
//  GenreListView.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import SwiftUI

struct GenreListView: View {
    let presenter: GenreListPresenter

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
            ContentUnavailableView("No genres",
                                   systemImage: "film",
                                   description: Text("There are no genres to show right now."))

        case .error(let message):
            ContentUnavailableView {
                Label("Couldn't load genres", systemImage: "wifi.exclamationmark")
            } description: {
                Text(message)
            } actions: {
                Button("Retry") {
                    Task { await presenter.didTapRetry() }
                }
                .buttonStyle(.borderedProminent)
            }

        case .loaded(let genres):
            List(genres) { genre in
                Button {
                    presenter.didSelect(genre)
                } label: {
                    HStack {
                        Text(genre.name)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.tertiary)
                    }
                    .contentShape(Rectangle())
                }
                .tint(.primary)
            }
            .listStyle(.insetGrouped)
        }
    }
}
