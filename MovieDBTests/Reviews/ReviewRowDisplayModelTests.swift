//
//  ReviewRowDisplayModelTests.swift
//  MovieDBTests
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation
import Testing
@testable import MovieDB

@Suite("Review row display model")
struct ReviewRowDisplayModelTests {

    @Test("Author falls back from name to username to author")
    func authorFallback() {
        #expect(ReviewRowDisplayModel(.stub(name: "Jane Doe")).author == "Jane Doe")
        #expect(ReviewRowDisplayModel(.stub(name: "", username: "goddard")).author == "goddard")
        #expect(ReviewRowDisplayModel(.stub(author: "fallback")).author == "fallback")
    }

    @Test("HTML tags are removed and Markdown is parsed")
    func contentCleanup() {
        let row = ReviewRowDisplayModel(.stub(content: "<em>Great</em> **film**\r\nLoved it."))
        #expect(String(row.content.characters) == "Great film\nLoved it.")
    }

    @Test("Long reviews are detected by length or by line count")
    func isLong() {
        #expect(!ReviewRowDisplayModel(.stub(content: "Short and sweet.")).isLong)
        #expect(ReviewRowDisplayModel(.stub(content: String(repeating: "a", count: 251))).isLong)
        #expect(ReviewRowDisplayModel(.stub(content: (1...7).map(String.init).joined(separator: "\n"))).isLong)
    }

    @Test("Dates parse with or without fractional seconds")
    func dates() {
        #expect(ReviewRowDisplayModel(.stub(createdAt: "2019-10-15T12:34:56.789Z")).date != nil)
        #expect(ReviewRowDisplayModel(.stub(createdAt: "2019-10-15T12:34:56Z")).date != nil)
        #expect(ReviewRowDisplayModel(.stub(createdAt: "not a date")).date == nil)
        #expect(ReviewRowDisplayModel(.stub(createdAt: nil)).date == nil)
    }
}
