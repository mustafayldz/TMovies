//
//  MovieService.swift
//  TMovies
//
//  Created by Mustafa yıldiz on 2026-04-20.
//

import Foundation

final class MovieService: MovieServiceProtocol {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func fetchBenedictMovies(page: Int) async throws -> MovieResponse {
        let response: MovieResponse = try await apiClient.request(.benedictMovies(page: page))
        return response
    }

    func fetchSimilarMovies(for movieID: Int, page: Int) async throws -> MovieResponse {
        let response: MovieResponse = try await apiClient.request(.similarMovies(movieID: movieID, page: page))
        return response
    }
}
