//
//  ProcessingView.swift
//  tbscan
//
//  Non-interruptible transition while ML inference runs.
//

import SwiftUI

struct ProcessingView: View {
    @ObservedObject var vm: ScreeningViewModel
    @Binding var path: [ScreeningStep]

    @State private var pulse = false

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "lungs.fill")
                .font(.system(size: 90))
                .foregroundColor(AppColor.primaryNavy)
                .scaleEffect(pulse ? 1.15 : 0.9)
                .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: pulse)

            Text("Analyzing X-ray...")
                .font(.title3).fontWeight(.semibold)
                .foregroundColor(AppColor.textPrimary)
            Text("This takes just a moment")
                .font(.subheadline)
                .foregroundColor(AppColor.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColor.background.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .task {
            pulse = true
            await vm.runClassification()
            // Replace processing step with result so back-nav skips it.
            await MainActor.run {
                path.removeAll { $0 == .processing }
                path.append(.result)
            }
        }
    }
}
