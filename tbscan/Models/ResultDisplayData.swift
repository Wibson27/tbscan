//
//  ResultDisplayData.swift
//  tbscan
//
//  Normalized view data for the triage result + referral report, built from
//  either an in-progress draft (ScreeningViewModel) or a saved ScreeningRecord.
//

import UIKit

struct ResultDisplayData {
    let patientName: String
    let patientAge: Int
    let patientSex: String
    let symptoms: [String]
    let notes: String?
    let scanDate: Date
    let image: UIImage?
    let result: ClassificationResult
    let risk: RiskLevel

    init?(vm: ScreeningViewModel) {
        guard let result = vm.result else { return nil }
        self.patientName = vm.patientName
        self.patientAge = Int(vm.patientAge) ?? 0
        self.patientSex = vm.patientSex
        var s: [String] = []
        if vm.symptomPersistentCough { s.append("Persistent cough (>2 weeks)") }
        if vm.symptomWeightLoss { s.append("Unexplained weight loss") }
        if vm.symptomNightSweats { s.append("Night sweats") }
        if vm.symptomFever { s.append("Fever") }
        if vm.symptomChestPain { s.append("Chest pain") }
        if vm.symptomCoughingBlood { s.append("Coughing blood") }
        if vm.symptomFatigue { s.append("Fatigue / weakness") }
        self.symptoms = s
        self.notes = vm.additionalNotes.isEmpty ? nil : vm.additionalNotes
        self.scanDate = Date()
        self.image = vm.xrayImage
        self.result = result
        self.risk = vm.riskLevel
    }

    init(record: ScreeningRecord) {
        self.patientName = record.patientName
        self.patientAge = Int(record.patientAge)
        self.patientSex = record.patientSex
        self.symptoms = record.selectedSymptoms
        self.notes = record.additionalNotes
        self.scanDate = record.scanDate
        self.image = record.xrayImage
        self.result = record.classificationResult
        self.risk = record.risk
    }
}
