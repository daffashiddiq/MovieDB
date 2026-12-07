//
//  DecodingTests.swift
//  MovieDBTests
//
//  Created by Daffashiddiq on 07/12/26.
//

import Foundation
import Testing
@testable import MovieDB

@Suite("Model decoding")
struct DecodingTests {

    @Test("Decodes the genre list")
    func genres() throws {
        let response = try decodeFixture(GenreResponse.self, from: "genres")
        #expect(!response.genres.isEmpty)
        #expect(response.genres.contains { $0.name == "Action" })
    }

    @Test("Decodes a discover page")
    func discoverPage() throws {
        let response = try decodeFixture(PagedResponse<Movie>.self, from: "discover_page1")
        #expect(response.page == 1)
        #expect(!response.results.isEmpty)
        #expect(response.totalPages > 0)
    }

    @Test("Decodes movie detail")
    func movieDetail() throws {
        let detail = try decodeFixture(MovieDetail.self, from: "movie_detail")
        #expect(detail.id == 550)
        #expect(detail.runtime != nil)
        #expect(detail.genres?.isEmpty == false)
    }

    @Test("Decodes a reviews page")
    func reviewsPage() throws {
        let response = try decodeFixture(PagedResponse<Review>.self, from: "reviews_page1")
        let first = try #require(response.results.first)
        #expect(!first.id.isEmpty)
        #expect(first.authorDetails != nil)
    }

    @Test("Decodes videos")
    func videos() throws {
        let response = try decodeFixture(VideoResponse.self, from: "videos")
        #expect(response.results.contains { $0.site == "YouTube" })
    }

    @Test("Null and empty fields don't break decoding")
    func nullFields() throws {
        let response = try decodeFixture(PagedResponse<Movie>.self, from: "movie_nulls")
        try #require(response.results.count == 2)

        let allNulls = response.results[0]
        #expect(allNulls.posterPath == nil)
        #expect(allNulls.backdropPath == nil)
        #expect(allNulls.overview == nil)
        #expect(allNulls.voteAverage == nil)
        #expect(allNulls.releaseDate == nil)

        let emptyDate = response.results[1]
        #expect(emptyDate.releaseDate == "")
    }

    @Test("Missing required fields fail to decode")
    func missingRequiredField() {
        let json = Data(#"{"id": 1}"#.utf8)   // no "title"
        #expect(throws: DecodingError.self) {
            try JSONDecoder.tmdb.decode(Movie.self, from: json)
        }
    }

    @Test("hasMore respects TMDB's 500-page limit")
    func hasMoreCap() throws {
        let fixture = try decodeFixture(PagedResponse<Movie>.self, from: "movie_nulls") // total_pages: 1001
        #expect(fixture.hasMore)

        let atLimit = PagedResponse<Genre>(page: 500, results: [], totalPages: 1001, totalResults: 20_020)
        #expect(!atLimit.hasMore)

        let lastPage = PagedResponse<Genre>(page: 3, results: [], totalPages: 3, totalResults: 60)
        #expect(!lastPage.hasMore)
    }
}
