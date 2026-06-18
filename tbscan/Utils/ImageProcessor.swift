//
//  ImageProcessor.swift
//  tbscan
//
//  Resize/crop helpers for storage and CoreML input (299x299).
//

import UIKit

enum ImageProcessor {
    /// JPEG-compress for Core Data storage. X-rays are large, so quality 0.7.
    static func compressedData(_ image: UIImage, quality: CGFloat = 0.7) -> Data? {
        image.jpegData(compressionQuality: quality)
    }

    /// Center-crop to a square and resize to the model's expected input size.
    static func resizedForModel(_ image: UIImage, size: CGFloat = 299) -> UIImage {
        let target = CGSize(width: size, height: size)
        let renderer = UIGraphicsImageRenderer(size: target)
        return renderer.image { _ in
            let aspect = max(target.width / image.size.width, target.height / image.size.height)
            let scaled = CGSize(width: image.size.width * aspect, height: image.size.height * aspect)
            let origin = CGPoint(x: (target.width - scaled.width) / 2,
                                 y: (target.height - scaled.height) / 2)
            image.draw(in: CGRect(origin: origin, size: scaled))
        }
    }
}
