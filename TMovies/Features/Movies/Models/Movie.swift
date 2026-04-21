//
//  Movie.swift
//  TMovies
//
//  Created by Mustafa yıldiz on 2026-04-20.
//

import Foundation

struct MovieResponse: Decodable {
    let page: Int
    let results: [Movie]
    let totalPages: Int
    let totalResults: Int

    enum CodingKeys: String, CodingKey {
        case page
        case results
        case totalPages = "total_pages"
        case totalResults = "total_results"
    }
}

struct Movie: Decodable, Identifiable, Equatable {
    let adult: Bool
    let backdropPath: String?
    let genreIDs: [Int]
    let id: Int
    let originalLanguage: String
    let originalTitle: String
    let overview: String
    let popularity: Double
    let posterPath: String?
    let releaseDate: String?
    let title: String
    let video: Bool
    let voteAverage: Double
    let voteCount: Int

    enum CodingKeys: String, CodingKey {
        case adult
        case backdropPath = "backdrop_path"
        case genreIDs = "genre_ids"
        case id
        case originalLanguage = "original_language"
        case originalTitle = "original_title"
        case overview
        case popularity
        case posterPath = "poster_path"
        case releaseDate = "release_date"
        case title
        case video
        case voteAverage = "vote_average"
        case voteCount = "vote_count"
    }
}

extension Movie {
    var posterURL: URL? {
        guard let posterPath else { return nil }
        return URL(string: Constants.imageBaseURL + posterPath)
    }

    var backdropURL: URL? {
        guard let backdropPath else { return nil }
        return URL(string: Constants.backdropBaseURL + backdropPath)
    }

    var displayImageURL: URL? {
        backdropURL ?? posterURL
    }

    var releaseYear: String {
        guard let releaseDate, releaseDate.count >= 4 else { return "" }
        return String(releaseDate.prefix(4))
    }

    var ratingText: String {
        String(format: "%.1f", voteAverage)
    }

    var hasVideo: Bool {
        video
    }
}

extension Movie {
    var genreNames: [String] {
        genreIDs.compactMap { id in
            switch id {
            case 28: return "Action"
            case 12: return "Adventure"
            case 14: return "Fantasy"
            case 18: return "Drama"
            case 35: return "Comedy"
            case 53: return "Thriller"
            case 878: return "Sci-Fi"
            case 10749: return "Romance"
            case 10751: return "Family"
            case 16: return "Animation"
            case 36: return "History"
            case 37: return "Western"
            case 80: return "Crime"
            case 10752: return "War"
            default: return nil
            }
        }
    }
}
