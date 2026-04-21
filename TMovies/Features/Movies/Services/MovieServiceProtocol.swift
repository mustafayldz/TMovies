//
//  MovieServiceProtocol.swift
//  TMovies
//
//  Created by Mustafa yıldiz on 2026-04-20.
//

import Foundation

protocol MovieServiceProtocol {
    func fetchBenedictMovies(page: Int) async throws -> MovieResponse
    func fetchSimilarMovies(for movieID: Int, page: Int) async throws -> MovieResponse
}
