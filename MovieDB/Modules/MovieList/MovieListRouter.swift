//
//  MovieListRouter.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import SwiftUI
import UIKit

@MainActor
final class MovieListRouter: MovieListRouterProtocol {
    weak var viewController: UIViewController?

    static func createModule(genre: Genre, service: MovieServiceProtocol = MovieService()) -> UIViewController {
        let router = MovieListRouter()
        let interactor = MovieListInteractor(service: service)
        let presenter = MovieListPresenter(genre: genre, interactor: interactor, router: router)

        let host = UIHostingController(rootView: MovieListView(presenter: presenter))
        host.title = genre.name
        router.viewController = host
        return host
    }

    func navigateToDetail(for movie: Movie) {
        // Temporary placeholder until the MovieDetail module exists.
        let placeholder = UIHostingController(rootView: Text(movie.overview ?? movie.title).padding())
        placeholder.title = movie.title
        viewController?.navigationController?.pushViewController(placeholder, animated: true)
    }
}
