//
//  ClassificationResult.swift
//  tbscan
//
//  ML result struct + risk-level triage logic.
//  The classifier ONLY returns confidences; the triage decision is app logic.
//

import SwiftUI

struct ClassificationResult {
    let topLabel: String                 // "Normal", "Pneumonia", or "Tuberculosis"
    let topConfidence: Double            // 0.0 - 1.0
    let allConfidences: [String: Double] // all 3 classes

    var normal: Double { allConfidences["Normal"] ?? 0 }
    var pneumonia: Double { allConfidences["Pneumonia"] ?? 0 }
    var tuberculosis: Double { allConfidences["Tuberculosis"] ?? 0 }
}

enum ClassLabel {
    static let normal = "Normal"
    static let pneumonia = "Pneumonia"
    static let tuberculosis = "Tuberculosis"
    static let all = [normal, pneumonia, tuberculosis]
}

enum RiskLevel: String {
    case low = "low"
    case followUp = "followup"
    case refer = "refer"
    case inconclusive = "inconclusive"

    static func from(_ result: ClassificationResult) -> RiskLevel {
        if result.topConfidence < 0.50 {
            return .inconclusive
        }
        switch result.topLabel {
        case ClassLabel.normal:
            return result.topConfidence > 0.70 ? .low : .inconclusive
        case ClassLabel.pneumonia:
            return .followUp
        case ClassLabel.tuberculosis:
            // Threshold intentionally lower than Normal/Pneumonia: for a
            // screening tool a missed TB referral is worse than a false alarm.
            // Calibrated against the trained model's recall of ~0.70.
            return result.topConfidence > 0.40 ? .refer : .inconclusive
        default:
            return .inconclusive
        }
    }

    var title: String {
        switch self {
        case .low: return "Low Risk — No Abnormalities Detected"
        case .followUp: return "Follow-Up Recommended — Possible Pneumonia Indicators"
        case .refer: return "Refer Immediately — Possible TB Indicators Detected"
        case .inconclusive: return "Inconclusive — Manual Review Needed"
        }
    }

    var shortLabel: String {
        switch self {
        case .low: return "Low Risk"
        case .followUp: return "Follow-Up"
        case .refer: return "Refer"
        case .inconclusive: return "Inconclusive"
        }
    }

    var color: Color {
        switch self {
        case .low: return AppColor.riskLow
        case .followUp: return AppColor.riskFollowUp
        case .refer: return AppColor.riskRefer
        case .inconclusive: return AppColor.riskInconclusive
        }
    }

    var iconName: String {
        switch self {
        case .low: return "checkmark.circle.fill"
        case .followUp: return "exclamationmark.triangle.fill"
        case .refer: return "exclamationmark.octagon.fill"
        case .inconclusive: return "questionmark.circle.fill"
        }
    }

    var recommendationTitle: String {
        switch self {
        case .low: return "No significant abnormalities detected in this X-ray."
        case .followUp: return "This X-ray shows indicators that may be consistent with pneumonia."
        case .refer: return "This X-ray shows indicators that may be consistent with tuberculosis."
        case .inconclusive: return "The AI could not determine a clear result from this X-ray."
        }
    }

    var recommendationBody: String {
        switch self {
        case .low:
            return "Recommendation: Routine follow-up. If symptoms persist, consider re-screening in 2 weeks."
        case .followUp:
            return "Recommendation: Refer patient for clinical evaluation at the nearest puskesmas or hospital. Consider a sputum test if symptoms include a productive cough."
        case .refer:
            return "Recommendation: Urgent referral for confirmatory testing. Patient should undergo sputum smear microscopy and/or GeneXpert MTB/RIF test. Contact your district TB program coordinator. While awaiting results, advise the patient on cough hygiene and limit close contact with others."
        case .inconclusive:
            return "Recommendation: The image may be poor quality. Try re-scanning with better lighting, or refer the X-ray for manual review by a radiologist."
        }
    }
}
