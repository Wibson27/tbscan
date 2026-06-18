//
//  ReferralReportGenerator.swift
//  tbscan
//
//  Renders the referral document SwiftUI view into a shareable UIImage.
//

import SwiftUI

enum ReferralReportGenerator {
    @MainActor
    static func makeImage(data: ResultDisplayData,
                          workerName: String,
                          facilityName: String,
                          district: String) -> UIImage? {
        let view = ReferralReportView(
            data: data,
            workerName: workerName.isEmpty ? "—" : workerName,
            facilityName: facilityName.isEmpty ? "—" : facilityName,
            district: district.isEmpty ? "—" : district
        )
        let renderer = ImageRenderer(content: view)
        renderer.scale = UIScreen.main.scale
        return renderer.uiImage
    }
}
