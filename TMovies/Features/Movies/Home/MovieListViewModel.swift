//
//  MovieListViewModel.swift
//  TMovies
//
//  Created by Mustafa yıldiz on 2026-04-20.
//

import Foundation

final class MovieListViewModel {

    enum State {
        case idle
        case loading
        case loaded([Movie])
        case loadingMore([Movie])
        case empty
        case error(String)
    }

    enum SortOption: String, CaseIterable {
        case titleAZ = "Title A–Z"
        case ratingHighToLow = "Rating ↓"
        case newestFirst = "Newest"
    }

    struct Filters {
        var minimumRating: Double?
        var genreID: Int?
    }

    private let service: MovieServiceProtocol

    private(set) var state: State = .idle {
        didSet {
            onStateChange?(state)
        }
    }

    var onStateChange: ((State) -> Void)?

    private var allMovies: [Movie] = []
    private var currentPage = 1
    private var totalPages = 1
    private var isFetching = false

    private(set) var selectedSort: SortOption = .titleAZ
    private(set) var filters = Filters()

    init(service: MovieServiceProtocol) {
        self.service = service
    }

    func fetchMovies() {
        guard !isFetching else { return }

        isFetching = true
        currentPage = 1
        totalPages = 1
        allMovies = []
        state = .loading

        Task {
            do {
                let response = try await service.fetchBenedictMovies(page: 1)

                self.allMovies = response.results
                self.currentPage = response.page
                self.totalPages = response.totalPages
                self.isFetching = false

                self.applyFiltersAndSorting()
            } catch {
                self.isFetching = false
                self.state = .error("Failed to load movies. Please try again.")
            }
        }
    }

    func loadNextPageIfNeeded() {
        guard !isFetching else { return }
        guard currentPage < totalPages else { return }

        isFetching = true
        state = .loadingMore(currentVisibleMovies())

        Task {
            do {
                let nextPage = currentPage + 1
                let response = try await service.fetchBenedictMovies(page: nextPage)

                self.appendUniqueMovies(response.results)
                self.currentPage = response.page
                self.totalPages = response.totalPages
                self.isFetching = false

                self.applyFiltersAndSorting()
            } catch {
                self.isFetching = false
                self.applyFiltersAndSorting()
            }
        }
    }

    func updateSort(_ sort: SortOption) {
        selectedSort = sort
        applyFiltersAndSorting()
    }

    func updateMinimumRating(_ rating: Double?) {
        filters.minimumRating = rating
        applyFiltersAndSorting()
    }


    func clearAllFilters() {
        filters = Filters()
        applyFiltersAndSorting()
    }

    private func currentVisibleMovies() -> [Movie] {
        var filtered = allMovies

        if let minimumRating = filters.minimumRating {
            filtered = filtered.filter { $0.voteAverage >= minimumRating }
        }

        if let genreID = filters.genreID {
            filtered = filtered.filter { $0.genreIDs.contains(genreID) }
        }

        switch selectedSort {
        case .titleAZ:
            filtered.sort {
                $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending
            }

        case .ratingHighToLow:
            filtered.sort { $0.voteAverage > $1.voteAverage }

        case .newestFirst:
            filtered.sort { ($0.releaseDate ?? "") > ($1.releaseDate ?? "") }
        }

        return filtered
    }

    private func applyFiltersAndSorting() {
        let filtered = currentVisibleMovies()

        if filtered.isEmpty {
            state = .empty
        } else {
            state = .loaded(filtered)
        }
    }
    
    func refreshFromScratch() {
        selectedSort = .titleAZ
        filters = Filters()
        fetchMovies()
    }
    
    private func appendUniqueMovies(_ newMovies: [Movie]) {
        let existingIDs = Set(allMovies.map(\.id))
        let uniqueNewMovies = newMovies.filter { !existingIDs.contains($0.id) }
        allMovies.append(contentsOf: uniqueNewMovies)
    }
}
