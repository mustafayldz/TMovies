//
//  AppCoordinator.swift
//  TMovies
//
//  Created by Mustafa yıldız on 2026-04-22.
//

import UIKit
import SwiftUI

final class AppCoordinator {

    let navigationController: UINavigationController

    init(navigationController: UINavigationController = UINavigationController()) {
        self.navigationController = navigationController
    }

    func start() {
        let movieListVC = MovieListViewController()
        movieListVC.onMovieSelected = { [weak self] movie in
            self?.showDetail(for: movie)
        }
        navigationController.setViewControllers([movieListVC], animated: false)
    }

    private func showDetail(for movie: Movie) {
        let stackDepth = navigationController.viewControllers.count
        let canShowHomeButton = stackDepth > 1

        let detailView = MovieDetailView(
            movie: movie,
            canShowHomeButton: canShowHomeButton,
            onMovieSelected: { [weak self] selectedMovie in
                self?.showDetail(for: selectedMovie)
            },
            onGoHome: { [weak self] in
                self?.popToRoot()
            }
        )

        let hostingController = UIHostingController(rootView: detailView)
        navigationController.pushViewController(hostingController, animated: true)
    }

    private func popToRoot() {
        navigationController.popToRootViewController(animated: true)
    }
}
