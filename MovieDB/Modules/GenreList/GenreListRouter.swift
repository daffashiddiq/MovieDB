//
//  GenreListRouter.swift
//  MovieDB
//
//  Created by Daffashiddiq on 08/12/26.
//

import SwiftUI
import UIKit

@MainActor
final class GenreListRouter: GenreListRouterProtocol {
    weak var viewController: UIViewController?

    static func createModule(service: MovieServiceProtocol = MovieService()) -> UIViewController {
        let router = GenreListRouter()
        let interactor = GenreListInteractor(service: service)
        let presenter = GenreListPresenter(interactor: interactor, router: router)

        let host = UIHostingController(rootView: GenreListView(presenter: presenter))
        host.title = "Genres"
        router.viewController = host
        return host
    }

    func navigateToMovies(for genre: Genre) {
        let movieList = MovieListRouter.createModule(genre: genre)
        viewController?.navigationController?.pushViewController(movieList, animated: true)
    }
}
