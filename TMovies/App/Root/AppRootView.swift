//
//  AppRootView.swift
//  TMovies
//
//  Created by Mustafa yıldiz on 2026-04-20.
//

import SwiftUI
import UIKit

struct AppRootView: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController {
        let movieListVC = MovieListViewController()
        let navigationController = UINavigationController(rootViewController: movieListVC)

        func pushDetail(for movie: Movie) {
            let stackDepth = navigationController.viewControllers.count
            let shouldShowHomeButton = stackDepth > 1

            let detailView = MovieDetailView(
                movie: movie,
                canShowHomeButton: shouldShowHomeButton,
                onMovieSelected: { selectedMovie in
                    pushDetail(for: selectedMovie)
                },
                onGoHome: {
                    navigationController.popToRootViewController(animated: true)
                }
            )

            let hostingController = UIHostingController(rootView: detailView)
            navigationController.pushViewController(hostingController, animated: true)
        }

        movieListVC.onMovieSelected = { movie in
            pushDetail(for: movie)
        }

        return navigationController
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) { }
}
