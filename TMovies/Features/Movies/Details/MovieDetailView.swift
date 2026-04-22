//
//  MovieDetailView.swift
//  TMovies
//
//  Created by Mustafa yıldiz on 2026-04-21.
//

import SwiftUI

struct MovieDetailView: View {
    @StateObject private var viewModel: MovieDetailViewModel

    let canShowHomeButton: Bool
    let onMovieSelected: ((Movie) -> Void)?
    let onGoHome: (() -> Void)?

    @Environment(\.dismiss) private var dismiss

    init(
        movie: Movie,
        canShowHomeButton: Bool = false,
        onMovieSelected: ((Movie) -> Void)? = nil,
        onGoHome: (() -> Void)? = nil
    ) {
        _viewModel = StateObject(wrappedValue: MovieDetailViewModel(movie: movie))
        self.canShowHomeButton = canShowHomeButton
        self.onMovieSelected = onMovieSelected
        self.onGoHome = onGoHome
    }

    var body: some View {
        GeometryReader { outerGeo in
            let screenWidth = outerGeo.size.width
            let horizontalPadding = max(16, min(screenWidth * 0.05, 24))
            let titleSize = max(24, min(screenWidth * 0.075, 32))

            ZStack(alignment: .top) {
                Color.black.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        StretchyHeroImageView(
                            movie: viewModel.movie,
                            width: screenWidth
                        )
                        .accessibilityHidden(true)

                        VStack(alignment: .leading, spacing: 18) {
                            HStack(spacing: 8) {
                                Text("TMDB \(viewModel.movie.ratingText)")
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.black)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(Color.yellow)
                                    .clipShape(Capsule())

                                Text(viewModel.movie.releaseYear)
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.82))
                            }
                            .accessibilityElement(children: .combine)
                            .accessibilityLabel("TMDB rating \(viewModel.movie.ratingText), released \(viewModel.movie.releaseYear)")

                            Text(viewModel.movie.title)
                                .font(.system(size: titleSize, weight: .bold))
                                .foregroundColor(.white)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                                .accessibilityAddTraits(.isHeader)

                            if !viewModel.movie.genreNames.isEmpty {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(viewModel.movie.genreNames, id: \.self) { genre in
                                            Text(genre)
                                                .font(.caption)
                                                .foregroundColor(.white)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 8)
                                                .background(Color.white.opacity(0.14))
                                                .clipShape(Capsule())
                                        }
                                    }
                                }
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Overview")
                                    .font(.headline)
                                    .foregroundColor(.white)

                                Text(viewModel.movie.overview.isEmpty ? "No overview available." : viewModel.movie.overview)
                                    .font(.body)
                                    .foregroundColor(.white.opacity(0.9))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .accessibilityElement(children: .combine)

                            // MARK: - Similar Movies
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Similar Movies")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .accessibilityAddTraits(.isHeader)

                                if viewModel.isLoadingSimilar {
                                    ProgressView()
                                        .tint(.white)
                                        .accessibilityLabel("Loading similar movies")
                                } else if let errorMessage = viewModel.similarErrorMessage {
                                    Text(errorMessage)
                                        .font(.subheadline)
                                        .foregroundColor(.white.opacity(0.8))
                                } else if viewModel.similarMovies.isEmpty {
                                    Text("No similar movies found.")
                                        .font(.subheadline)
                                        .foregroundColor(.white.opacity(0.8))
                                } else {
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(alignment: .top, spacing: 14) {
                                            ForEach(viewModel.similarMovies) { movie in
                                                Button {
                                                    onMovieSelected?(movie)
                                                } label: {
                                                    SimilarMovieCardView(movie: movie)
                                                }
                                                .buttonStyle(.plain)
                                                .accessibilityLabel("\(movie.title), \(movie.releaseYear), rated \(movie.ratingText)")
                                                .accessibilityHint("Double tap to view details")
                                            }
                                        }
                                        .padding(.vertical, 4)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, horizontalPadding)
                        .padding(.top, 18)
                        .padding(.bottom, 28)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.black)
                    }
                }
                .coordinateSpace(name: "SCROLL")

                topBar(safeTop: outerGeo.safeAreaInsets.top)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .task {
            await viewModel.fetchSimilarMovies()
        }
    }

    @ViewBuilder
    private func topBar(safeTop: CGFloat) -> some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(Color.black.opacity(0.45))
                    .clipShape(Circle())
            }
            .accessibilityLabel("Go back")

            Spacer()

            if canShowHomeButton {
                Button {
                    onGoHome?()
                } label: {
                    Image(systemName: "house.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 40, height: 40)
                        .background(Color.black.opacity(0.45))
                        .clipShape(Circle())
                }
                .accessibilityLabel("Go to home")
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, safeTop + 8)
        .zIndex(10)
    }
}

private struct StretchyHeroImageView: View {
    let movie: Movie
    let width: CGFloat
    @State private var didTimeout = false

    var body: some View {
        GeometryReader { geo in
            let baseHeight = max(240, min(width * 0.72, 360))
            let minY = geo.frame(in: .named("SCROLL")).minY
            let pullDown = max(0, minY)
            let scale = 1 + min(pullDown / 600, 0.22)

            ZStack {
                if let imageURL = movie.backdropURL ?? movie.posterURL {
                    AsyncImage(url: imageURL) { phase in
                        switch phase {
                        case .empty:
                            ZStack {
                                Color.black

                                Image("logo")
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: width, height: baseHeight)
                                    .clipped()
                                    .opacity(0.35)

                                if !didTimeout {
                                    ProgressView()
                                        .tint(.white)
                                }
                            }
                            .onAppear {
                                didTimeout = false
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                    didTimeout = true
                                }
                            }

                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFit()
                                .frame(width: width, height: baseHeight)
                                .background(Color.black)
                                .scaleEffect(scale, anchor: .center)

                        case .failure:
                            ZStack {
                                Color.black
                                Image("logo")
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: width, height: baseHeight)
                                    .clipped()
                            }

                        @unknown default:
                            ZStack {
                                Color.black
                                Image("logo")
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: width, height: baseHeight)
                                    .clipped()
                            }
                        }
                    }
                } else {
                    ZStack {
                        Color.black
                        Image("logo")
                            .resizable()
                            .scaledToFill()
                            .frame(width: width, height: baseHeight)
                            .clipped()
                    }
                }

                LinearGradient(
                    colors: [
                        .clear,
                        .clear,
                        .black.opacity(0.12),
                        .black.opacity(0.35),
                        .black.opacity(0.75)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .frame(width: width, height: baseHeight)
            .clipped()
        }
        .frame(height: max(240, min(width * 0.72, 360)))
    }
}

#Preview {
    MovieDetailView(movie: .mock)
}

extension Movie {
    static let mock = Movie(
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
