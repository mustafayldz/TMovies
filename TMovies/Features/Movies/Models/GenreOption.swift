//
//  GenreOption.swift
//  TMovies
//
//  Created by Mustafa yıldiz on 2026-04-21.
//

import Foundation

struct GenreOption: Identifiable, Hashable {
    let id: Int
    let name: String

    static let all: [GenreOption] = [
        GenreOption(id: 28, name: "Action"),
        GenreOption(id: 12, name: "Adventure"),
        GenreOption(id: 14, name: "Fantasy"),
        GenreOption(id: 18, name: "Drama"),
        GenreOption(id: 35, name: "Comedy"),
        GenreOption(id: 53, name: "Thriller"),
        GenreOption(id: 878, name: "Sci-Fi"),
        GenreOption(id: 10749, name: "Romance"),
        GenreOption(id: 10751, name: "Family"),
        GenreOption(id: 16, name: "Animation"),
        GenreOption(id: 36, name: "History"),
        GenreOption(id: 37, name: "Western"),
        GenreOption(id: 80, name: "Crime"),
        GenreOption(id: 10752, name: "War")
    ]
}
