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

    func openExternally(_ url: URL) {
        UIApplication.shared.open(url)
    }
}
