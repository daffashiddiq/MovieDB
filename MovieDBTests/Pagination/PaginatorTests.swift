//
//  PaginatorTests.swift
//  MovieDBTests
//
//  Created by Daffashiddiq on 08/12/26.
//

import Testing
@testable import MovieDB

@MainActor
@Suite("Paginator")
struct PaginatorTests {

    // MARK: - Helpers

    private let source = FakePageSource()

    private func makeSUT() -> Paginator<Genre> {
        Paginator { [source] page in try await source.fetch(page) }
    }

    private func genres(_ ids: [Int]) -> [Genre] {
        ids.map { Genre(id: $0, name: "Genre \($0)") }
    }

    private func page(_ number: Int, _ ids: [Int], hasMore: Bool = true) -> Result<Page<Genre>, Error> {
        .success(Page(items: genres(ids), page: number, hasMore: hasMore))
    }

    private func loadedItems(_ sut: Paginator<Genre>) -> [Genre] {
        if case .loaded(let items) = sut.state { return items }
        return []
    }

    /// Loads page 1 (ids 1...20) so a test can start from a list that already has items.
    private func makeLoadedSUT() async -> Paginator<Genre> {
        source.responses[1] = page(1, Array(1...20))
        let sut = makeSUT()
        await sut.loadFirstPageIfNeeded()
        return sut
    }

    // MARK: - First page

    @Test("First page loads into the loaded state")
    func firstPageLoads() async {
        let sut = await makeLoadedSUT()

        #expect(sut.state == .loaded(genres(Array(1...20))))
        #expect(sut.footer == .hidden)
        #expect(source.requestedPages == [1])
    }

    @Test("Empty first page shows the empty state")
    func firstPageEmpty() async {
        source.responses[1] = page(1, [], hasMore: false)
        let sut = makeSUT()

        await sut.loadFirstPageIfNeeded()

        #expect(sut.state == .empty)
    }

    @Test("First page failure shows a full-screen error")
    func firstPageFails() async {
        source.responses[1] = .failure(APIError.noInternet)
        let sut = makeSUT()

        await sut.loadFirstPageIfNeeded()

        #expect(sut.state == .error(APIError.noInternet.userMessage))
    }

    @Test("Cancellation is not treated as an error")
    func cancellationResetsToIdle() async {
        source.responses[1] = .failure(CancellationError())
        let sut = makeSUT()

        await sut.loadFirstPageIfNeeded()

        #expect(sut.state == .idle)
    }

    @Test("Loading the first page twice only requests it once")
    func firstPageLoadsOnce() async {
        let sut = await makeLoadedSUT()

        await sut.loadFirstPageIfNeeded()

        #expect(source.requestedPages == [1])
    }

    // MARK: - Next pages

    @Test("An item near the end loads the next page")
    func nearEndLoadsNextPage() async {
        let sut = await makeLoadedSUT()
        source.responses[2] = page(2, Array(21...40))

        await sut.itemDidAppear(Genre(id: 18, name: "Genre 18"))

        #expect(source.requestedPages == [1, 2])
        #expect(loadedItems(sut).count == 40)
    }

    @Test("An item near the top does not load more")
    func nearTopDoesNothing() async {
        let sut = await makeLoadedSUT()

        await sut.itemDidAppear(Genre(id: 1, name: "Genre 1"))

        #expect(source.requestedPages == [1])
    }

    @Test("Stops at the last page")
    func lastPageStops() async {
        source.responses[1] = page(1, Array(1...20), hasMore: false)
        let sut = makeSUT()
        await sut.loadFirstPageIfNeeded()

        await sut.itemDidAppear(Genre(id: 20, name: "Genre 20"))

        #expect(sut.footer == .end)
        #expect(source.requestedPages == [1])
    }

    // MARK: - Errors on later pages

    @Test("A failed later page keeps the loaded items")
    func laterPageFailureKeepsItems() async {
        let sut = await makeLoadedSUT()
        source.responses[2] = .failure(APIError.timeout)

        await sut.itemDidAppear(Genre(id: 20, name: "Genre 20"))

        #expect(loadedItems(sut).count == 20)
        #expect(sut.footer == .error(APIError.timeout.userMessage))
    }

    @Test("After a footer error only Retry loads more")
    func footerErrorBlocksAutoLoad() async {
        let sut = await makeLoadedSUT()
        source.responses[2] = .failure(APIError.timeout)
        await sut.itemDidAppear(Genre(id: 20, name: "Genre 20"))

        // Scrolling again must not retry by itself
        await sut.itemDidAppear(Genre(id: 20, name: "Genre 20"))
        #expect(source.requestedPages == [1, 2])

        // Retry does
        source.responses[2] = page(2, Array(21...40))
        await sut.retry()
        #expect(source.requestedPages == [1, 2, 2])
        #expect(loadedItems(sut).count == 40)
        #expect(sut.footer == .hidden)
    }

    // MARK: - Duplicates

    @Test("Duplicate items across pages are dropped")
    func duplicatesRemoved() async {
        let sut = await makeLoadedSUT()
        source.responses[2] = page(2, Array(16...35))   // 16...20 already loaded

        await sut.itemDidAppear(Genre(id: 20, name: "Genre 20"))

        let ids = loadedItems(sut).map(\.id)
        #expect(ids.count == 35)
        #expect(Set(ids).count == ids.count)
    }

    @Test("A page of only duplicates loads the next page automatically")
    func duplicateOnlyPageLoadsNext() async {
        let sut = await makeLoadedSUT()
        source.responses[2] = page(2, Array(1...20))    // nothing new
        source.responses[3] = page(3, Array(21...40))

        await sut.itemDidAppear(Genre(id: 20, name: "Genre 20"))

        #expect(source.requestedPages == [1, 2, 3])
        #expect(loadedItems(sut).count == 40)
    }

    // MARK: - Refresh

    @Test("Refresh replaces the items with a new first page")
    func refreshReplacesItems() async {
        let sut = await makeLoadedSUT()
        source.responses[2] = page(2, Array(21...40))
        await sut.itemDidAppear(Genre(id: 20, name: "Genre 20"))

        source.responses[1] = page(1, Array(100...119))
        await sut.refresh()

        #expect(sut.state == .loaded(genres(Array(100...119))))
        #expect(source.requestedPages == [1, 2, 1])
    }
}

// MARK: - Test double

/// Returns a preset result for each page number and records what was requested.
@MainActor
private final class FakePageSource {
    var responses: [Int: Result<Page<Genre>, Error>] = [:]
    private(set) var requestedPages: [Int] = []

    func fetch(_ page: Int) async throws -> Page<Genre> {
        requestedPages.append(page)
        guard let response = responses[page] else { throw APIError.unknown }
        return try response.get()
    }
}
