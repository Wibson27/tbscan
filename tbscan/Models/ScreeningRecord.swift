//
//  ScreeningRecord.swift
//  tbscan
//
//  Core Data managed object for a saved screening. Persistence uses a
//  programmatic NSManagedObjectModel (see PersistenceController) so no
//  .xcdatamodeld file is required.
//

import CoreData
import UIKit

@objc(ScreeningRecord)
public class ScreeningRecord: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var scanDate: Date

    @NSManaged public var patientName: String
    @NSManaged public var patientAge: Int16
    @NSManaged public var patientSex: String

    @NSManaged public var symptomPersistentCough: Bool
    @NSManaged public var symptomWeightLoss: Bool
    @NSManaged public var symptomNightSweats: Bool
    @NSManaged public var symptomFever: Bool
    @NSManaged public var symptomChestPain: Bool
    @NSManaged public var symptomCoughingBlood: Bool
    @NSManaged public var symptomFatigue: Bool
    @NSManaged public var additionalNotes: String?

    @NSManaged public var xrayImageData: Data?

    @NSManaged public var classificationLabel: String
    @NSManaged public var confidenceNormal: Double
    @NSManaged public var confidencePneumonia: Double
    @NSManaged public var confidenceTB: Double
    @NSManaged public var riskLevel: String
}

extension ScreeningRecord: Identifiable {}

extension ScreeningRecord {
    static let entityName = "ScreeningRecord"

    static func fetchRequest() -> NSFetchRequest<ScreeningRecord> {
        NSFetchRequest<ScreeningRecord>(entityName: entityName)
    }

    var risk: RiskLevel {
        RiskLevel(rawValue: riskLevel) ?? .inconclusive
    }

    var topConfidence: Double {
        max(confidenceNormal, confidencePneumonia, confidenceTB)
    }

    var xrayImage: UIImage? {
        guard let data = xrayImageData else { return nil }
        return UIImage(data: data)
    }

    var classificationResult: ClassificationResult {
        ClassificationResult(
            topLabel: classificationLabel,
            topConfidence: topConfidence,
            allConfidences: [
                ClassLabel.normal: confidenceNormal,
                ClassLabel.pneumonia: confidencePneumonia,
                ClassLabel.tuberculosis: confidenceTB
            ]
        )
    }

    var selectedSymptoms: [String] {
        var s: [String] = []
        if symptomPersistentCough { s.append("Persistent cough (>2 weeks)") }
        if symptomWeightLoss { s.append("Unexplained weight loss") }
        if symptomNightSweats { s.append("Night sweats") }
        if symptomFever { s.append("Fever") }
        if symptomChestPain { s.append("Chest pain") }
        if symptomCoughingBlood { s.append("Coughing blood") }
        if symptomFatigue { s.append("Fatigue / weakness") }
        return s
    }
}
