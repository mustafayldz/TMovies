//
//  TMoviesTests.swift
//  TMoviesTests
//
//  Created by Mustafa yildiz on 2026-04-20.
//

import Testing
@testable import TMovies

@MainActor
struct TMoviesTests {

    // MARK: - Fetch

    @Test
    func fetchMovies_success_setsLoadedState() async throws {
        let service = MockMovieService()
        let expectedMovies = [Movie.testMock]
        service.benedictMoviesResponse = MovieResponse(page: 1, results: expectedMovies, totalPages: 1, totalResults: 1)

        let viewModel = MovieListViewModel(service: service)
        var capturedState: MovieListViewModel.State?
        viewModel.onStateChange = { capturedState = $0 }

        await viewModel.fetchMovies().value

        switch capturedState {
        case .loaded(let movies):
            #expect(movies == expectedMovies)
        default:
            Issue.record("Expected loaded state, got \(String(describing: capturedState))")
        }
    }

    @Test
    func fetchMovies_empty_setsEmptyState() async throws {
        let service = MockMovieService()
        service.benedictMoviesResponse = MovieResponse(page: 1, results: [], totalPages: 1, totalResults: 0)

        let viewModel = MovieListViewModel(service: service)
        var capturedState: MovieListViewModel.State?
        viewModel.onStateChange = { capturedState = $0 }

        await viewModel.fetchMovies().value

        switch capturedState {
        case .empty:
            #expect(true)
        default:
            Issue.record("Expected empty state, got \(String(describing: capturedState))")
        }
    }

    @Test
    func fetchMovies_failure_setsErrorState() async throws {
        let service = MockMovieService()
        service.error = TestError.sample

        let viewModel = MovieListViewModel(service: service)
        var capturedState: MovieListViewModel.State?
        viewModel.onStateChange = { capturedState = $0 }

        await viewModel.fetchMovies().value

        switch capturedState {
        case .error(let message):
            #expect(message == "Failed to load movies. Please try again.")
        default:
            Issue.record("Expected error state, got \(String(describing: capturedState))")
        }
    }

    // MARK: - Sort

    @Test
    func updateSort_titleAZ_sortsByTitleAscending() async throws {
        let movies = [
            Movie.testMock(id: 1, title: "Zorro"),
            Movie.testMock(id: 2, title: "Avengers"),
            Movie.testMock(id: 3, title: "Muppets")
        ]
        let viewModel = try await viewModelWithMovies(movies)

        viewModel.updateSort(.titleAZ)

        guard case .loaded(let sorted) = viewModel.state else {
            Issue.record("Expected loaded state"); return
        }
        #expect(sorted.map(\.title) == ["Avengers", "Muppets", "Zorro"])
    }

    @Test
    func updateSort_ratingHighToLow_sortsByRatingDescending() async throws {
        let movies = [
            Movie.testMock(id: 1, title: "A", voteAverage: 6.0),
            Movie.testMock(id: 2, title: "B", voteAverage: 9.0),
            Movie.testMock(id: 3, title: "C", voteAverage: 7.5)
        ]
        let viewModel = try await viewModelWithMovies(movies)

        viewModel.updateSort(.ratingHighToLow)

        guard case .loaded(let sorted) = viewModel.state else {
            Issue.record("Expected loaded state"); return
        }
        #expect(sorted.map(\.voteAverage) == [9.0, 7.5, 6.0])
    }

    @Test
    func updateSort_newestFirst_sortsByReleaseDateDescending() async throws {
        let movies = [
            Movie.testMock(id: 1, title: "Old", releaseDate: "2010-01-01"),
            Movie.testMock(id: 2, title: "New", releaseDate: "2023-06-15"),
            Movie.testMock(id: 3, title: "Mid", releaseDate: "2018-03-20")
        ]
        let viewModel = try await viewModelWithMovies(movies)

        viewModel.updateSort(.newestFirst)

        guard case .loaded(let sorted) = viewModel.state else {
            Issue.record("Expected loaded state"); return
        }
        #expect(sorted.map(\.title) == ["New", "Mid", "Old"])
    }

    // MARK: - Filter

    @Test
    func updateMinimumRating_filtersOutLowRatedMovies() async throws {
        let movies = [
            Movie.testMock(id: 1, title: "High", voteAverage: 8.5),
            Movie.testMock(id: 2, title: "Low",  voteAverage: 5.0)
        ]
        let viewModel = try await viewModelWithMovies(movies)

        viewModel.updateMinimumRating(7.0)

        guard case .loaded(let filtered) = viewModel.state else {
            Issue.record("Expected loaded state"); return
        }
        #expect(filtered.count == 1)
        #expect(filtered.first?.title == "High")
    }

    @Test
    func updateMinimumRating_allBelowThreshold_setsEmptyState() async throws {
        let movies = [
            Movie.testMock(id: 1, title: "Low1", voteAverage: 4.0),
            Movie.testMock(id: 2, title: "Low2", voteAverage: 5.0)
        ]
        let viewModel = try await viewModelWithMovies(movies)

        viewModel.updateMinimumRating(7.0)

        switch viewModel.state {
        case .empty:
            #expect(true)
        default:
            Issue.record("Expected empty state when all movies filtered out")
        }
    }

    @Test
    func clearAllFilters_restoresAllMovies() async throws {
        let movies = [
            Movie.testMock(id: 1, title: "High", voteAverage: 9.0),
            Movie.testMock(id: 2, title: "Low",  voteAverage: 4.0)
        ]
        let viewModel = try await viewModelWithMovies(movies)
        viewModel.updateMinimumRating(7.0)

        viewModel.clearAllFilters()

        guard case .loaded(let all) = viewModel.state else {
            Issue.record("Expected loaded state after clearing filters"); return
        }
        #expect(all.count == 2)
    }

    // MARK: - Helpers

    private func viewModelWithMovies(_ movies: [Movie]) async throws -> MovieListViewModel {
        let service = MockMovieService()
        service.benedictMoviesResponse = MovieResponse(page: 1, results: movies, totalPages: 1, totalResults: movies.count)
        let viewModel = MovieListViewModel(service: service)
        await viewModel.fetchMovies().value
        return viewModel
    }
}

// MARK: - Mock

final class MockMovieService: MovieServiceProtocol {
    var benedictMoviesResponse: MovieResponse?
    var similarMoviesResponse: MovieResponse?
    var error: Error?

    func fetchBenedictMovies(page: Int) async throws -> MovieResponse {
        if let error { throw error }
        return benedictMoviesResponse ?? MovieResponse(page: 1, results: [], totalPages: 1, totalResults: 0)
    }

    func fetchSimilarMovies(for movieID: Int, page: Int) async throws -> MovieResponse {
        if let error { throw error }
        return similarMoviesResponse ?? MovieResponse(page: 1, results: [], totalPages: 1, totalResults: 0)
    }
}

enum TestError: Error {
    case sample
}

// MARK: - Movie test factory

extension Movie {
    static var testMock: Movie { testMock() }

    static func testMock(
        id: Int = 284052,
        title: String = "Doctor Strange",
        voteAverage: Double = 7.419,
        releaseDate: String? = "2016-10-25",
        genreIDs: [Int] = [28, 12, 14]
    ) -> Movie {
        Movie(
            adult: false,
            backdropPath: "/9BBTo63ANSmhC4e6r62OJFuK2GL.jpg",
            genreIDs: genreIDs,
            id: id,
            originalLanguage: "en",
            originalTitle: title,
            overview: "A brilliant but arrogant surgeon discovers a new path.",
            popularity: 13.4612,
            posterPath: "/xf8PbyQcR5ucXErmZNzdKR0s8ya.jpg",
            releaseDate: releaseDate,
            title: title,
            video: false,
            voteAverage: voteAverage,
            voteCount: 23315
        )
    }
}
