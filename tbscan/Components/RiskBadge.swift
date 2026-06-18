//
//  RiskBadge.swift
//  tbscan
//

import SwiftUI

struct RiskBadge: View {
    let risk: RiskLevel

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: risk.iconName)
                .font(.caption2)
            Text(risk.shortLabel)
                .font(.caption)
                .fontWeight(.semibold)
        }
        .foregroundColor(.white)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(risk.color)
        .clipShape(Capsule())
    }
}

struct RiskDot: View {
    let risk: RiskLevel
    var size: CGFloat = 10

    var body: some View {
        Circle()
            .fill(risk.color)
            .frame(width: size, height: size)
    }
}
