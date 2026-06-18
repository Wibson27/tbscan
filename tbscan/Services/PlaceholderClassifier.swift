//
//  PlaceholderClassifier.swift
//  tbscan
//
//  TODO: Replace with RealChestXRayClassifier when the .mlmodel is trained.
//  Returns a mock classification (random class + realistic confidences) so the
//  whole app runs end-to-end without the real CoreML model.
//

import UIKit

final class PlaceholderClassifier: ChestXRayClassifier {
    func classify(image: UIImage) async throws -> ClassificationResult {
        // Artificial delay to simulate on-device inference.
        try await Task.sleep(nanoseconds: 1_500_000_000)

        let classes = ClassLabel.all
        let primary = classes.randomElement()!
        let primaryConf = Double.random(in: 0.60...0.95)
        let remaining = 1.0 - primaryConf
        let second = Double.random(in: 0...remaining)
        let third = remaining - second

        var confs: [String: Double] = [:]
        let others = classes.filter { $0 != primary }.shuffled()
        confs[primary] = primaryConf
        confs[others[0]] = second
        confs[others[1]] = third

        return ClassificationResult(
            topLabel: primary,
            topConfidence: primaryConf,
            allConfidences: confs
        )
    }
}
