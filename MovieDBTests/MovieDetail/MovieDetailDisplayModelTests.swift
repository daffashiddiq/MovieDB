//
//  MovieDetailDisplayModelTests.swift
//  MovieDBTests
//
//  Created by Daffashiddiq on 08/12/26.
//

import Testing
@testable import MovieDB

@Suite("MovieDetail display model")
struct MovieDetailDisplayModelTests {

    @Test("Formats the year and runtime", arguments: [
        (nil as Int?, "1999"),
        (0, "1999"),
        (45, "1999 · 45m"),
        (139, "1999 · 2h 19m"),
    ])
    func metaLine(runtime: Int?, expected: String) {
        let model = MovieDetailDisplayModel(MovieDetail.stub(runtime: runtime))
        #expect(model.metaLine == expected)
    }

    @Test("A missing overview shows a placeholder", arguments: [nil as String?, ""])
    func emptyOverview(overview: String?) {
        let model = MovieDetailDisplayModel(MovieDetail.stub(overview: overview))
        #expect(model.overview == "No overview available.")
    }

    @Test("The rating is hidden when there are no votes")
    func ratingHiddenWithoutVotes() {
        let model = MovieDetailDisplayModel(MovieDetail.stub(voteCount: 0))
        #expect(model.rating == nil)
    }
}
