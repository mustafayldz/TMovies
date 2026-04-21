//
//  MovieDetailViewModel.swift
//  TMovies
//
//  Created by Mustafa yıldiz on 2026-04-21.
//

import Foundation
import Combine

@MainActor
final class MovieDetailViewModel: ObservableObject {
    @Published var similarMovies: [Movie] = []
    @Published var isLoadingSimilar = false
    @Published var similarErrorMessage: String?

    let movie: Movie
    private let service: MovieServiceProtocol

    init(movie: Movie, service: MovieServiceProtocol) {
        self.movie = movie
        self.service = service
    }

    convenience init(movie: Movie) {
        self.init(movie: movie, service: MovieService(apiClient: APIClient()))
    }

    func fetchSimilarMovies() async {
        isLoadingSimilar = true
        similarErrorMessage = nil

        do {
            let response = try await service.fetchSimilarMovies(for: movie.id, page: 1)
            similarMovies = response.results
        } catch {
            similarErrorMessage = "Failed to load similar movies."
        }

        isLoadingSimilar = false
    }
}
