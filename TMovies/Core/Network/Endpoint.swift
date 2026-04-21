//
//  Endpoint.swift
//  TMovies
//
//  Created by Mustafa yıldiz on 2026-04-20.
//

import Foundation

enum Endpoint {
    case benedictMovies(page: Int)
    case similarMovies(movieID: Int, page: Int)

    var path: String {
        switch self {
        case .benedictMovies:
            return "/discover/movie"
        case .similarMovies(let movieID, _):
            return "/movie/\(movieID)/similar"
        }
    }

    var queryItems: [URLQueryItem] {
        switch self {
        case .benedictMovies(let page):
            return [
                URLQueryItem(name: "api_key", value: Constants.apiKey),
                URLQueryItem(name: "with_people", value: "\(Constants.benedictPersonID)"),
                URLQueryItem(name: "page", value: "\(page)")
            ]

        case .similarMovies(_, let page):
            return [
                URLQueryItem(name: "api_key", value: Constants.apiKey),
                URLQueryItem(name: "page", value: "\(page)")
            ]
        }
    }
}
