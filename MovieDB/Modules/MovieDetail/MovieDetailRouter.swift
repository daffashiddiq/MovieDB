//
//  MovieDetailRouter.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import SwiftUI
import UIKit

@MainActor
final class MovieDetailRouter: MovieDetailRouterProtocol {
    weak var viewController: UIViewController?

    static func createModule(movie: Movie, service: MovieServiceProtocol = MovieService()) -> UIViewController {
        let router = MovieDetailRouter()
        let interactor = MovieDetailInteractor(service: service)
        let presenter = MovieDetailPresenter(movie: movie, interactor: interactor, router: router)

        let host = UIHostingController(rootView: MovieDetailView(presenter: presenter))
        host.navigationItem.largeTitleDisplayMode = .never
        router.viewController = host
        return host
    }

    func presentTrailer(_ trailers: [Video], movieTitle: String) {
        // Temporary until the Trailer module exists: open the first trailer on YouTube.
        guard let url = trailers.first?.youtubeWatchURL else { return }
        UIApplication.shared.open(url)
    }

    func navigateToReviews(movieId: Int, movieTitle: String) {
        // Temporary placeholder until the ReviewList module exists.
        let placeholder = UIHostingController(rootView: Text("Reviews for \(movieTitle)"))
        placeholder.title = "Reviews"
        viewController?.navigationController?.pushViewController(placeholder, animated: true)
    }
}
