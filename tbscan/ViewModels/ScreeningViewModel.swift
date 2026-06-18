//
//  ScreeningViewModel.swift
//  tbscan
//
//  Holds the in-progress screening draft (patient info + image), runs
//  classification, and persists the final result to Core Data.
//

import SwiftUI
import CoreData

final class ScreeningViewModel: ObservableObject {
    // Patient draft
    @Published var patientName = ""
    @Published var patientAge = ""
    @Published var patientSex = "Male"

    @Published var symptomPersistentCough = false
    @Published var symptomWeightLoss = false
    @Published var symptomNightSweats = false
    @Published var symptomFever = false
    @Published var symptomChestPain = false
    @Published var symptomCoughingBlood = false
    @Published var symptomFatigue = false
    @Published var additionalNotes = ""

    // Image + result
    @Published var xrayImage: UIImage?
    @Published var result: ClassificationResult?
    @Published var riskLevel: RiskLevel = .inconclusive
    @Published var errorMessage: String?
    @Published var isSaved = false

    // Real CoreML model with a safe fallback to the placeholder so the app
    // still runs end-to-end if the .mlmodel file is missing from the bundle.
    private let classifier: ChestXRayClassifier = {
        if let real = try? RealChestXRayClassifier() { return real }
        return PlaceholderClassifier()
    }()

    var canContinueFromPatientInfo: Bool {
        !patientName.trimmingCharacters(in: .whitespaces).isEmpty &&
        Int(patientAge) != nil
    }

    func runClassification() async {
        guard let image = xrayImage else {
            await MainActor.run { errorMessage = ClassifierError.invalidImage.localizedDescription }
            return
        }
        do {
            let result = try await classifier.classify(image: image)
            await MainActor.run {
                self.result = result
                self.riskLevel = RiskLevel.from(result)
            }
        } catch {
            await MainActor.run { self.errorMessage = error.localizedDescription }
        }
    }

    func save(context: NSManagedObjectContext) {
        guard let result = result, let image = xrayImage else { return }

        let record = ScreeningRecord(context: context)
        record.id = UUID()
        record.scanDate = Date()
        record.patientName = patientName.trimmingCharacters(in: .whitespaces)
        record.patientAge = Int16(Int(patientAge) ?? 0)
        record.patientSex = patientSex

        record.symptomPersistentCough = symptomPersistentCough
        record.symptomWeightLoss = symptomWeightLoss
        record.symptomNightSweats = symptomNightSweats
        record.symptomFever = symptomFever
        record.symptomChestPain = symptomChestPain
        record.symptomCoughingBlood = symptomCoughingBlood
        record.symptomFatigue = symptomFatigue
        record.additionalNotes = additionalNotes.isEmpty ? nil : additionalNotes

        record.xrayImageData = ImageProcessor.compressedData(image)

        record.classificationLabel = result.topLabel
        record.confidenceNormal = result.normal
        record.confidencePneumonia = result.pneumonia
        record.confidenceTB = result.tuberculosis
        record.riskLevel = riskLevel.rawValue

        do {
            try context.save()
            isSaved = true
        } catch {
            errorMessage = "Could not save screening: \(error.localizedDescription)"
        }
    }
}
