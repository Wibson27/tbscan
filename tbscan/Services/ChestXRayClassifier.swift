//
//  ChestXRayClassifier.swift
//  tbscan
//
//  Protocol all classifiers conform to. Swapping the placeholder for the real
//  CoreML model is a one-line change at the injection site (see ScreeningViewModel).
//

import UIKit

protocol ChestXRayClassifier {
    func classify(image: UIImage) async throws -> ClassificationResult
}

enum ClassifierError: Error, LocalizedError {
    case invalidImage
    case noResults
    case modelUnavailable

    var errorDescription: String? {
        switch self {
        case .invalidImage: return "The selected image could not be read."
        case .noResults: return "The model returned no results."
        case .modelUnavailable: return "The screening model is not available."
        }
    }
}
