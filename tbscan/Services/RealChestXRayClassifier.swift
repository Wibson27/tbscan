//
//  RealChestXRayClassifier.swift
//  tbscan
//
//  Real CoreML + Vision classifier backed by ChestXRayModel.mlmodel.
//  Loaded by Bundle URL so the class works regardless of whether Xcode
//  auto-generated a model class for the file.
//

import CoreML
import Vision
import UIKit

final class RealChestXRayClassifier: ChestXRayClassifier {
    private let vnModel: VNCoreMLModel

    init() throws {
        // Try a few common filenames so the integration is tolerant of the
        // user not having renamed the Create ML export.
        let candidates = ["ChestXRayModel", "ChestXRay", "ChestXRay 1"]
        var foundURL: URL?
        for name in candidates {
            if let url = Bundle.main.url(forResource: name, withExtension: "mlmodelc") {
                foundURL = url; break
            }
        }
        guard let url = foundURL else {
            throw ClassifierError.modelUnavailable
        }
        let mlModel = try MLModel(contentsOf: url, configuration: MLModelConfiguration())
        self.vnModel = try VNCoreMLModel(for: mlModel)
    }

    func classify(image: UIImage) async throws -> ClassificationResult {
        guard let cgImage = image.cgImage else {
            throw ClassifierError.invalidImage
        }
        return try await withCheckedThrowingContinuation { continuation in
            let request = VNCoreMLRequest(model: vnModel) { request, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                guard let observations = request.results as? [VNClassificationObservation],
                      let top = observations.first else {
                    continuation.resume(throwing: ClassifierError.noResults)
                    return
                }

                var confs: [String: Double] = [:]
                for obs in observations {
                    confs[obs.identifier] = Double(obs.confidence)
                }

                // Backfill the three expected labels in case the model emits
                // only a top-1; downstream code expects all three keys.
                for label in ClassLabel.all where confs[label] == nil {
                    confs[label] = 0
                }

                let result = ClassificationResult(
                    topLabel: top.identifier,
                    topConfidence: Double(top.confidence),
                    allConfidences: confs
                )
                continuation.resume(returning: result)
            }

            request.imageCropAndScaleOption = .centerCrop
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}
