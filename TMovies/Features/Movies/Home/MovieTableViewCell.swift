//
//  MovieTableViewCell.swift
//  TMovies
//
//  Created by Mustafa yıldiz on 2026-04-20.
//

import UIKit

final class MovieTableViewCell: UITableViewCell {
    static let reuseIdentifier = "MovieTableViewCell"

    private let posterImageView = UIImageView()
    private let titleLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        posterImageView.image = UIImage(systemName: "photo")
        titleLabel.text = nil
    }

    private func setupUI() {
        selectionStyle = .none

        posterImageView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(posterImageView)
        contentView.addSubview(titleLabel)

        posterImageView.backgroundColor = .systemGray5
        posterImageView.contentMode = .scaleAspectFill
        posterImageView.clipsToBounds = true
        posterImageView.layer.cornerRadius = 8
        posterImageView.image = UIImage(systemName: "photo")

        titleLabel.font = .preferredFont(forTextStyle: .headline)
        titleLabel.numberOfLines = 2
        titleLabel.textColor = .label

        NSLayoutConstraint.activate([
            posterImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            posterImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            posterImageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            posterImageView.widthAnchor.constraint(equalToConstant: 60),
            posterImageView.heightAnchor.constraint(equalToConstant: 90),

            titleLabel.leadingAnchor.constraint(equalTo: posterImageView.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }

    func configure(with movie: Movie) {
        titleLabel.text = movie.title

        isAccessibilityElement = true
        accessibilityLabel = "\(movie.title), \(movie.releaseYear), rated \(movie.ratingText)"
        accessibilityHint = "Double tap to view details"
        posterImageView.isAccessibilityElement = false
        titleLabel.isAccessibilityElement = false

        posterImageView.image = UIImage(named: "logo") ?? UIImage(systemName: "photo")
        posterImageView.contentMode = .scaleAspectFill
        posterImageView.clipsToBounds = true

        Task { [weak self] in
            guard let self else { return }

            if let posterPath = movie.posterPath, !posterPath.isEmpty {
                let image = await ImageLoader.shared.loadImage(from: posterPath)

                if let image {
                    self.posterImageView.image = image
                    self.posterImageView.contentMode = .scaleAspectFill
                } else {
                    self.posterImageView.image = UIImage(named: "logo") ?? UIImage(systemName: "photo")
                    self.posterImageView.contentMode = .scaleAspectFill
                }
            } else {
                self.posterImageView.image = UIImage(named: "logo") ?? UIImage(systemName: "photo")
                self.posterImageView.contentMode = .scaleAspectFill
            }
        }
    }
}
