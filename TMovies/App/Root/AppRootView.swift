//
//  AppRootView.swift
//  TMovies
//
//  Created by Mustafa yıldız on 2026-04-20.
//

import SwiftUI
import UIKit

struct AppRootView: UIViewControllerRepresentable {

    func makeCoordinator() -> AppCoordinator {
        AppCoordinator()
    }

    func makeUIViewController(context: Context) -> UIViewController {
        let coordinator = context.coordinator
        coordinator.start()
        return coordinator.navigationController
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) { }
}
