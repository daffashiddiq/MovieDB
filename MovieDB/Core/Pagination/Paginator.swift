//
//  Paginator.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class Paginator<Item: Identifiable> {
    typealias Fetch = @MainActor (_ page: Int) async throws -> Page<Item>

    // Observed by the view (through the presenter)
    private(set) var state: ViewState<[Item]> = .idle
    private(set) var footer: FooterState = .hidden

    // NOT Observed
    private let fetch: Fetch
    private let prefetchThreshold: Int
    @ObservationIgnored private var items: [Item] = []
    @ObservationIgnored private var seenIDs: Set<Item.ID> = []
    @ObservationIgnored private var nextPage = 1
    @ObservationIgnored private var hasMore = true
    @ObservationIgnored private var isLoading = false
    @ObservationIgnored private var generation = 0

    init(prefetchThreshold: Int = 5, fetch: @escaping Fetch) {
        self.prefetchThreshold = prefetchThreshold
        self.fetch = fetch
    }

    // MARK: - Public API

    func loadFirstPageIfNeeded() async {
        guard case .idle = state else { return }
        await loadNextPage()
    }

    func itemDidAppear(_ item: Item) async {
        if case .error = footer { return }   // after a failure, only Retry loads more
        guard items.suffix(prefetchThreshold).contains(where: { $0.id == item.id }) else { return }
        await loadNextPage()
    }

    func retry() async {
        footer = .hidden
        await loadNextPage()
    }

    func refresh() async {
        generation += 1
        isLoading = false
        nextPage = 1
        hasMore = true
        await loadNextPage()
    }

    // MARK: - Loading

    private func loadNextPage() async {
        guard !isLoading, hasMore else { return }
        isLoading = true
        let page = nextPage
        let currentGeneration = generation

        if items.isEmpty {
            state = .loading
        } else if page > 1 {
            footer = .loading
        }

        do {
            let result = try await fetch(page)
            guard currentGeneration == generation else { return }

            let addedCount = apply(result)
            isLoading = false

            if addedCount == 0 && hasMore {
                await loadNextPage()
            }
        } catch {
            guard currentGeneration == generation else { return }
            isLoading = false
            handle(APIError.from(error))
        }
    }

    private func apply(_ result: Page<Item>) -> Int {
        if result.page == 1 {
            items = []
            seenIDs = []
        }
        let newItems = result.items.filter { seenIDs.insert($0.id).inserted }
        items += newItems
        nextPage = result.page + 1
        hasMore = result.hasMore
        state = items.isEmpty ? .empty : .loaded(items)
        footer = hasMore ? .hidden : .end
        return newItems.count
    }

    private func handle(_ error: APIError) {
        if error == .cancelled {
            if items.isEmpty { state = .idle }
            footer = .hidden
            return
        }
        if items.isEmpty {
            state = .error(error.userMessage)
        } else {
            footer = .error(error.userMessage)
        }
    }
}
