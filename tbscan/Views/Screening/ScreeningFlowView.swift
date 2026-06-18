//
//  ScreeningFlowView.swift
//  tbscan
//
//  Coordinator for the screening flow: Patient Info -> Capture -> Processing -> Result.
//

import SwiftUI

enum ScreeningStep: Hashable {
    case capture
    case processing
    case result
}

struct ScreeningFlowView: View {
    @StateObject private var vm = ScreeningViewModel()
    @State private var path: [ScreeningStep] = []
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack(path: $path) {
            PatientInfoView(vm: vm, path: $path)
                .navigationDestination(for: ScreeningStep.self) { step in
                    switch step {
                    case .capture:
                        ImageCaptureView(vm: vm, path: $path)
                    case .processing:
                        ProcessingView(vm: vm, path: $path)
                    case .result:
                        TriageResultView(vm: vm, mode: .new) { dismiss() }
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                    }
                }
        }
    }
}
