//
//  ConfidenceChartView.swift
//  tbscan
//
//  Horizontal bar chart of per-class confidence (Swift Charts).
//

import SwiftUI
import Charts

struct ConfidenceChartView: View {
    let result: ClassificationResult

    private struct Bar: Identifiable {
        let id = UUID()
        let label: String
        let value: Double
        let color: Color
    }

    private var bars: [Bar] {
        [
            Bar(label: ClassLabel.normal, value: result.normal, color: AppColor.riskLow),
            Bar(label: ClassLabel.pneumonia, value: result.pneumonia, color: AppColor.riskFollowUp),
            Bar(label: ClassLabel.tuberculosis, value: result.tuberculosis, color: AppColor.riskRefer)
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "AI Analysis Details")

            Chart(bars) { bar in
                BarMark(
                    x: .value("Confidence", bar.value),
                    y: .value("Class", bar.label)
                )
                .foregroundStyle(bar.color)
                .annotation(position: .trailing) {
                    Text(bar.value, format: .percent.precision(.fractionLength(1)))
                        .font(.caption).monospacedDigit()
                        .foregroundColor(AppColor.textSecondary)
                }
            }
            .chartXScale(domain: 0...1)
            .chartXAxis {
                AxisMarks(format: .percent, values: [0, 0.25, 0.5, 0.75, 1.0])
            }
            .frame(height: 160)

            Text("Higher percentage = stronger indicator")
                .font(.caption).foregroundColor(AppColor.textSecondary)
        }
        .card()
    }
}
