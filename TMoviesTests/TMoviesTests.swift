//
//  TMoviesTests.swift
//  TMoviesTests
//
//  Created by Mustafa yıldiz on 2026-04-20.
//

import Testing
@testable import TMovies

@MainActor
struct TMoviesTests {

    @Test
    func fetchMovies_success_setsLoadedState() async throws {
        let service = MockMovieService()

        let expectedMovies = [Movie.testMock]

        service.benedictMoviesResponse = MovieResponse(
            page: 1,
            results: expectedMovies,
            totalPages: 1,
            totalResults: 1
        )

        let viewModel = MovieListViewModel(service: service)

        var capturedState: MovieListViewModel.State?

        viewModel.onStateChange = { state in
            capturedState = state
        }

        viewModel.fetchMovies()

        try await Task.sleep(nanoseconds: 300_000_000)

        switch capturedState {
        case .loaded(let movies):
            #expect(movies == expectedMovies)
        default:
            Issue.record("Expected loaded state")
        }
    }

    @Test
    func fetchMovies_empty_setsEmptyState() async throws {
        let service = MockMovieService()

        service.benedictMoviesResponse = MovieResponse(
            page: 1,
            results: [],
            totalPages: 1,
            totalResults: 0
        )

        let viewModel = MovieListViewModel(service: service)

        var capturedState: MovieListViewModel.State?

        viewModel.onStateChange = { state in
            capturedState = state
        }

        viewModel.fetchMovies()

        try await Task.sleep(nanoseconds: 300_000_000)

        switch capturedState {
        case .empty:
            #expect(true)
        default:
            Issue.record("Expected empty state")
        }
    }

    @Test
    func fetchMovies_failure_setsErrorState() async throws {
        let service = MockMovieService()
        service.error = TestError.sample

        let viewModel = MovieListViewModel(service: service)

        var capturedState: MovieListViewModel.State?

        viewModel.onStateChange = { state in
            capturedState = state
        }

        viewModel.fetchMovies()

        try await Task.sleep(nanoseconds: 300_000_000)

        switch capturedState {
        case .error(let message):
            #expect(message == "Failed to load movies. Please try again.")
        default:
            Issue.record("Expected error state")
        }
    }
}

final class MockMovieService: MovieServiceProtocol {
    var benedictMoviesResponse: MovieResponse?
    var similarMoviesResponse: MovieResponse?
    var error: Error?

    func fetchBenedictMovies(page: Int) async throws -> MovieResponse {
        if let error { throw error }
        return benedictMoviesResponse ?? MovieResponse(
            page: 1,
            results: [],
            totalPages: 1,
            totalResults: 0
        )
    }

    func fetchSimilarMovies(for movieID: Int, page: Int) async throws -> MovieResponse {
        if let error { throw error }
        return similarMoviesResponse ?? MovieResponse(
            page: 1,
            results: [],
            totalPages: 1,
            totalResults: 0
        )
    }
}

enum TestError: Error {
    case sample
}

extension Movie {
    static var testMock: Movie {
        Movie(
            adult: false,
            backdropPath: "/9BBTo63ANSmhC4e6r62OJFuK2GL.jpg",
            genreIDs: [28, 12, 14],
            id: 284052,
            originalLanguage: "en",
            originalTitle: "Doctor Strange",
            overview: "A brilliant but arrogant surgeon discovers a new path.",
            popularity: 13.4612,
            posterPath: "/xf8PbyQcR5ucXErmZNzdKR0s8ya.jpg",
            releaseDate: "2016-10-25",
            title: "Doctor Strange",
            video: false,
            voteAverage: 7.419,
            voteCount: 23315
        )
    }
}
