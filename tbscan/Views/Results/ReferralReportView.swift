//
//  ReferralReportView.swift
//  tbscan
//
//  The shareable referral document layout. Rendered to a UIImage via ImageRenderer.
//

import SwiftUI

struct ReferralReportView: View {
    let data: ResultDisplayData
    let workerName: String
    let facilityName: String
    let district: String

    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 2) {
                Text("TBScan Screening Report")
                    .font(.title3).fontWeight(.bold)
                    .foregroundColor(.white)
                Text("\(facilityName), \(district)")
                    .font(.caption).foregroundColor(.white.opacity(0.9))
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(AppColor.primaryNavy)

            VStack(alignment: .leading, spacing: 14) {
                group {
                    row("Patient", data.patientName)
                    row("Age / Sex", "\(data.patientAge)  ·  \(data.patientSex)")
                    row("Date", data.scanDate.formatted(date: .numeric, time: .shortened))
                    row("Screened by", workerName)
                }

                Divider()

                // Result banner
                VStack(alignment: .leading, spacing: 6) {
                    Text("SCREENING RESULT").font(.caption).foregroundColor(AppColor.textSecondary)
                    HStack {
                        Image(systemName: data.risk.iconName)
                        Text(data.risk.shortLabel.uppercased()).fontWeight(.bold)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(data.risk.color)
                    .cornerRadius(8)

                    Text("AI Confidence — Normal: \(pct(data.result.normal))  |  Pneumonia: \(pct(data.result.pneumonia))  |  TB: \(pct(data.result.tuberculosis))")
                        .font(.caption2).foregroundColor(AppColor.textSecondary)
                }

                if !data.symptoms.isEmpty {
                    Divider()
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Reported Symptoms").font(.caption).foregroundColor(AppColor.textSecondary)
                        ForEach(data.symptoms, id: \.self) { s in
                            Text("✓ \(s)").font(.caption)
                        }
                    }
                }

                if let image = data.image {
                    Divider()
                    Image(uiImage: image)
                        .resizable().scaledToFit()
                        .frame(maxHeight: 180)
                        .frame(maxWidth: .infinity)
                        .cornerRadius(8)
                }

                Divider()
                VStack(alignment: .leading, spacing: 4) {
                    Text("Recommended Action").font(.caption).foregroundColor(AppColor.textSecondary)
                    Text(data.risk.recommendationTitle).font(.caption).fontWeight(.semibold)
                    Text(data.risk.recommendationBody).font(.caption2).foregroundColor(AppColor.textPrimary)
                }

                // Disclaimer
                Text("⚠️ AI screening tool — not a medical diagnosis. Confirm with sputum test / radiologist review.")
                    .font(.caption2)
                    .foregroundColor(AppColor.textPrimary)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppColor.disclaimerBG)
                    .cornerRadius(8)
            }
            .padding()
        }
        .frame(width: 380)
        .background(AppColor.cardWhite)
    }

    private func group<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) { content() }
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text(label).font(.caption).foregroundColor(AppColor.textSecondary).frame(width: 90, alignment: .leading)
            Text(value).font(.caption).fontWeight(.medium).foregroundColor(AppColor.textPrimary)
            Spacer()
        }
    }

    private func pct(_ v: Double) -> String {
        v.formatted(.percent.precision(.fractionLength(0)))
    }
}
