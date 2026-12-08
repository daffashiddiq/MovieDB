//
//  MovieDetailContracts.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import Foundation

protocol MovieDetailInteractorProtocol: Sendable {
    func fetchDetail(id: Int) async throws -> MovieDetail
    func fetchTrailers(movieId: Int) async throws -> [Video]
    func fetchReviews(movieId: Int, page: Int) async throws -> PagedResponse<Review>
}

@MainActor
protocol MovieDetailRouterProtocol: AnyObject {
    func openExternally(_ url: URL)
}
