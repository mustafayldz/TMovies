//
//  NetworkError.swift
//  TMovies
//
//  Created by Mustafa yıldiz on 2026-04-20.
//

import Foundation

enum NetworkError: Error, LocalizedError {
    case invalidURL
       case invalidResponse
       case serverError(Int)
       case decodingFailed

       var errorDescription: String? {
           switch self {
           case .invalidURL:
               return "Invalid URL."
           case .invalidResponse:
               return "Invalid server response."
           case .serverError(let code):
               return "Server error: \(code)"
           case .decodingFailed:
               return "Failed to decode data."
           }
       }
}
