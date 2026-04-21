//
//  ImageLoader.swift
//  TMovies
//
//  Created by Mustafa yıldiz on 2026-04-20.
//

import Foundation
import UIKit

final class ImageLoader {
    static let shared = ImageLoader()

    private let cache = NSCache<NSString, UIImage>()

    private init() {}

    func loadImage(from path: String?) async -> UIImage? {
        guard let path else { return nil }

        let urlString = Constants.imageBaseURL + path

        if let cachedImage = cache.object(forKey: urlString as NSString) {
            return cachedImage
        }

        guard let url = URL(string: urlString) else { return nil }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            guard let image = UIImage(data: data) else { return nil }

            cache.setObject(image, forKey: urlString as NSString)
            return image
        } catch {
            print("Image load failed:", error.localizedDescription)
            return nil
        }
    }
}
