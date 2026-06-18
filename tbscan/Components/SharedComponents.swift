//
//  SharedComponents.swift
//  tbscan
//
//  Small reusable building blocks: card container, buttons, chips, stat card,
//  screening summary card.
//

import SwiftUI

// MARK: - Card container

struct CardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(AppLayout.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColor.cardWhite)
            .cornerRadius(AppLayout.cardRadius)
            .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

extension View {
    func card() -> some View { modifier(CardModifier()) }
}

// MARK: - Buttons

struct PrimaryButton: View {
    let title: String
    var systemImage: String? = nil
    var enabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                if let systemImage { Image(systemName: systemImage) }
                Text(title).fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .frame(height: AppLayout.buttonHeight)
            .background(enabled ? AppColor.primaryNavy : AppColor.textSecondary.opacity(0.4))
            .foregroundColor(.white)
            .cornerRadius(AppLayout.buttonRadius)
        }
        .disabled(!enabled)
    }
}

struct SecondaryButton: View {
    let title: String
    var systemImage: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                if let systemImage { Image(systemName: systemImage) }
                Text(title).fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .frame(height: AppLayout.buttonHeight)
            .background(AppColor.primaryNavy.opacity(0.08))
            .foregroundColor(AppColor.primaryNavy)
            .cornerRadius(AppLayout.buttonRadius)
        }
    }
}

// MARK: - Symptom chip

struct SymptomChip: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.caption)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(AppColor.primaryNavy.opacity(0.08))
            .foregroundColor(AppColor.primaryNavy)
            .clipShape(Capsule())
    }
}

// MARK: - Dashboard stat

struct StatCard: View {
    let count: Int
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 6) {
                Circle().fill(color).frame(width: 8, height: 8)
                Text("\(count)")
                    .font(.title3).fontWeight(.bold)
                    .foregroundColor(AppColor.textPrimary)
            }
            Text(label)
                .font(.caption)
                .foregroundColor(AppColor.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Screening summary card (used in Home recents & History rows)

struct ScreeningCardView: View {
    let record: ScreeningRecord

    var body: some View {
        HStack(spacing: 12) {
            RiskDot(risk: record.risk, size: 12)
            VStack(alignment: .leading, spacing: 2) {
                Text(record.patientName)
                    .font(.subheadline).fontWeight(.semibold)
                    .foregroundColor(AppColor.textPrimary)
                Text("\(record.patientAge) yrs · \(record.patientSex)")
                    .font(.caption)
                    .foregroundColor(AppColor.textSecondary)
                Text(record.scanDate.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption2)
                    .foregroundColor(AppColor.textSecondary)
            }
            Spacer()
            RiskBadge(risk: record.risk)
        }
        .card()
    }
}

// MARK: - Section header

struct SectionHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.title3).fontWeight(.semibold)
            .foregroundColor(AppColor.textPrimary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
