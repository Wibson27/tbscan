//
//  SettingsView.swift
//  tbscan
//

import SwiftUI
import CoreData

struct SettingsView: View {
    @Environment(\.managedObjectContext) private var context
    @EnvironmentObject private var auth: AuthService
    @AppStorage(AppStorageKey.workerName) private var workerName = ""
    @AppStorage(AppStorageKey.facilityName) private var facilityName = ""
    @AppStorage(AppStorageKey.district) private var district = ""

    @State private var showClearConfirm = false
    @State private var shareCSV: URL?
    @State private var showShare = false
    @State private var showChangePIN = false

    private var appVersion: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(v) (\(b))"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Profile") {
                    labeled("Health worker name", $workerName)
                    labeled("Facility / Puskesmas", $facilityName)
                    labeled("District", $district)
                }

                Section("Security") {
                    Button {
                        showChangePIN = true
                    } label: {
                        Label("Change PIN", systemImage: "lock.rotation")
                    }
                    if auth.availableBiometry != .none {
                        Toggle(isOn: Binding(
                            get: { auth.biometricEnabled },
                            set: { auth.biometricEnabled = $0 })
                        ) {
                            Label("Unlock with \(auth.availableBiometry.label)",
                                  systemImage: auth.availableBiometry.icon)
                        }
                        .tint(AppColor.primaryNavy)
                    } else {
                        HStack {
                            Label("Biometrics", systemImage: "lock")
                            Spacer()
                            Text("Not available").font(.caption)
                                .foregroundColor(AppColor.textSecondary)
                        }
                    }
                    Button {
                        auth.lock()
                    } label: {
                        Label("Lock App Now", systemImage: "lock.fill")
                    }
                }

                Section("About") {
                    info("App version", appVersion)
                    info("Model version", AppInfo.modelVersion)
                    info("Classes", AppInfo.modelClasses)
                    info("Model trained", AppInfo.modelTrainedDate)
                    Text("TBScan runs an AI model entirely on-device. No internet connection is required and no patient data leaves the phone.")
                        .font(.caption).foregroundColor(AppColor.textSecondary)
                }

                Section("Privacy & Data") {
                    Text(AppInfo.privacyText)
                        .font(.caption).foregroundColor(AppColor.textSecondary)
                    Button {
                        exportCSV()
                    } label: {
                        Label("Export All Data (CSV)", systemImage: "square.and.arrow.up")
                    }
                    Button(role: .destructive) {
                        showClearConfirm = true
                    } label: {
                        Label("Clear All History", systemImage: "trash.fill")
                    }
                }

                Section("Legal") {
                    NavigationLink {
                        ScrollView {
                            Text(AppInfo.fullDisclaimer)
                                .font(.callout)
                                .padding(AppLayout.screenMargin)
                        }
                        .navigationTitle("Disclaimer")
                        .navigationBarTitleDisplayMode(.inline)
                    } label: {
                        Label("Full Medical Disclaimer", systemImage: "doc.text")
                    }
                }
            }
            .navigationTitle("Settings")
            .alert("Clear all history?", isPresented: $showClearConfirm) {
                Button("Delete All", role: .destructive) { clearAll() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will permanently delete all screening records. This cannot be undone.")
            }
            .sheet(isPresented: $showShare) {
                if let shareCSV { ActivityView(items: [shareCSV]) }
            }
            .sheet(isPresented: $showChangePIN) {
                ChangePINSheet()
                    .environmentObject(auth)
            }
        }
    }

    private func labeled(_ label: String, _ binding: Binding<String>) -> some View {
        HStack {
            Text(label).foregroundColor(AppColor.textSecondary)
            Spacer()
            TextField(label, text: binding)
                .multilineTextAlignment(.trailing)
        }
    }

    private func info(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).foregroundColor(AppColor.textSecondary)
            Spacer()
            Text(value).foregroundColor(AppColor.textPrimary)
        }
    }

    private func clearAll() {
        let request: NSFetchRequest<NSFetchRequestResult> = NSFetchRequest(entityName: ScreeningRecord.entityName)
        let delete = NSBatchDeleteRequest(fetchRequest: request)
        _ = try? context.execute(delete)
        try? context.save()
        context.reset()
    }

    private func exportCSV() {
        let request = ScreeningRecord.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "scanDate", ascending: false)]
        guard let records = try? context.fetch(request) else { return }

        var csv = "Date,Patient,Age,Sex,Risk,Label,Normal,Pneumonia,TB\n"
        let df = ISO8601DateFormatter()
        for r in records {
            let name = r.patientName.replacingOccurrences(of: ",", with: " ")
            csv += "\(df.string(from: r.scanDate)),\(name),\(r.patientAge),\(r.patientSex),\(r.risk.shortLabel),\(r.classificationLabel),\(r.confidenceNormal),\(r.confidencePneumonia),\(r.confidenceTB)\n"
        }

        let url = FileManager.default.temporaryDirectory.appendingPathComponent("tbscan_export.csv")
        try? csv.data(using: .utf8)?.write(to: url)
        shareCSV = url
        showShare = true
    }
}

// MARK: - Change PIN sheet

struct ChangePINSheet: View {
    @EnvironmentObject var auth: AuthService
    @Environment(\.dismiss) private var dismiss

    enum Phase { case current, new, confirm, done }
    @State private var phase: Phase = .current
    @State private var current = ""
    @State private var newPin = ""
    @State private var confirm = ""
    @State private var error = false
    @State private var message = "Enter current PIN"

    var body: some View {
        VStack(spacing: 24) {
            Text("Change PIN").font(.title2).fontWeight(.bold)
            Text(message)
                .foregroundColor(error ? AppColor.riskRefer : AppColor.textSecondary)
                .multilineTextAlignment(.center)

            PINKeypadView(
                pin: pinBinding,
                length: 4,
                errored: error
            )
            .onChange(of: current) { handle(.current, $0) }
            .onChange(of: newPin) { handle(.new, $0) }
            .onChange(of: confirm) { handle(.confirm, $0) }

            Spacer()

            Button("Cancel") { dismiss() }
                .foregroundColor(AppColor.textSecondary)
        }
        .padding(AppLayout.screenMargin)
        .background(AppColor.background.ignoresSafeArea())
    }

    private var pinBinding: Binding<String> {
        switch phase {
        case .current: return $current
        case .new: return $newPin
        case .confirm, .done: return $confirm
        }
    }

    private func handle(_ p: Phase, _ value: String) {
        guard p == phase, value.count == 4 else { return }
        switch phase {
        case .current:
            if auth.verifyPIN(value) {
                phase = .new
                message = "Choose new PIN"
                error = false
            } else {
                error = true
                message = "Incorrect — try again"
                UINotificationFeedbackGenerator().notificationOccurred(.error)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { current = "" }
            }
        case .new:
            phase = .confirm
            message = "Confirm new PIN"
            error = false
        case .confirm:
            if newPin == value {
                auth.setPIN(value)
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                dismiss()
            } else {
                error = true
                message = "PINs don't match — try again"
                UINotificationFeedbackGenerator().notificationOccurred(.error)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    newPin = ""; confirm = ""; phase = .new
                    message = "Choose new PIN"
                }
            }
        case .done: break
        }
    }
}
