//
//  SimilarMovieCardView.swift
//  TMovies
//
//  Created by Mustafa yıldiz on 2026-04-21.
//

import SwiftUI

struct SimilarMovieCardView: View {
    let movie: Movie

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            AsyncImage(url: movie.posterURL ?? movie.backdropURL) { phase in
                switch phase {
                case .empty:
                    ZStack {
                        Color.gray.opacity(0.2)
                        ProgressView()
                    }

                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()

                case .failure:
                    ZStack {
                        Color.gray.opacity(0.2)
                        Image(systemName: "photo")
                            .foregroundColor(.white.opacity(0.8))
                    }

                @unknown default:
                    Color.gray.opacity(0.2)
                }
            }
            .frame(width: 140, height: 210)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .accessibilityHidden(true)

            Text(movie.title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .lineLimit(2)

            HStack(spacing: 6) {
                Text(movie.releaseYear)
                Text("•")
                Text(movie.ratingText)
            }
            .font(.caption)
            .foregroundColor(.white.opacity(0.75))
        }
        .frame(width: 140, alignment: .leading)
    }
}
