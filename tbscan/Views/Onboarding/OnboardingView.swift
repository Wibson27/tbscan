//
//  OnboardingView.swift
//  tbscan
//
//  4-step onboarding: welcome → facility → quick guide w/ disclaimer
//  acknowledgement → security (set PIN + optional biometric). Each step
//  is gated by simple validity checks.
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage(AppStorageKey.hasCompletedOnboarding) private var hasCompletedOnboarding = false
    @AppStorage(AppStorageKey.workerName) private var workerName = ""
    @AppStorage(AppStorageKey.facilityName) private var facilityName = ""
    @AppStorage(AppStorageKey.district) private var district = ""

    @EnvironmentObject var auth: AuthService

    @State private var step = 0
    @State private var acknowledgedDisclaimer = false

    // PIN setup
    @State private var pinPhase: PINPhase = .set
    @State private var setPin = ""
    @State private var confirmPin = ""
    @State private var pinError = false
    @State private var enableBiometric = true

    enum PINPhase { case set, confirm }
    private let pinLength = 4

    var body: some View {
        ZStack {
            AppColor.background.ignoresSafeArea()
            TabView(selection: $step) {
                welcome.tag(0)
                facilitySetup.tag(1)
                quickGuide.tag(2)
                securitySetup.tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
        }
    }

    // MARK: Step 1 — Welcome

    private var welcome: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "lungs.fill")
                .font(.system(size: 80))
                .foregroundColor(AppColor.primaryNavy)
            Text("TBScan")
                .font(.largeTitle).fontWeight(.bold)
                .foregroundColor(AppColor.primaryNavy)
            Text("AI-powered chest X-ray screening for community health workers")
                .font(.body).multilineTextAlignment(.center)
                .foregroundColor(AppColor.textSecondary)
                .padding(.horizontal, 40)
            Spacer()
            PrimaryButton(title: "Get Started") { withAnimation { step = 1 } }
            Spacer().frame(height: 40)
        }
        .padding(AppLayout.screenMargin)
    }

    // MARK: Step 2 — Facility

    private var facilitySetup: some View {
        VStack(alignment: .leading, spacing: 20) {
            Spacer().frame(height: 20)
            Text("Facility Setup")
                .font(.largeTitle).fontWeight(.bold)
            Text("This information auto-populates your referral reports.")
                .font(.subheadline).foregroundColor(AppColor.textSecondary)

            VStack(spacing: 14) {
                labeledField("Health worker name", text: $workerName)
                labeledField("Facility / Puskesmas name", text: $facilityName)
                labeledField("District / Kabupaten", text: $district)
            }
            .padding(.top, 8)

            Spacer()
            PrimaryButton(title: "Continue", enabled: facilityValid) {
                withAnimation { step = 2 }
            }
            Spacer().frame(height: 40)
        }
        .padding(AppLayout.screenMargin)
    }

    private var facilityValid: Bool {
        !workerName.trimmingCharacters(in: .whitespaces).isEmpty &&
        !facilityName.trimmingCharacters(in: .whitespaces).isEmpty &&
        !district.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private func labeledField(_ label: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.caption).foregroundColor(AppColor.textSecondary)
            TextField(label, text: text).textFieldStyle(.roundedBorder)
        }
    }

    // MARK: Step 3 — Guide + disclaimer ack

    private var quickGuide: some View {
        VStack(alignment: .leading, spacing: 20) {
            Spacer().frame(height: 20)
            Text("Quick Guide").font(.largeTitle).fontWeight(.bold)

            guideRow("camera.fill", "Photograph the X-ray on a lightbox or screen")
            guideRow("waveform.path.ecg", "The AI will assess the risk level")
            guideRow("square.and.arrow.up", "Share the referral report instantly")

            DisclaimerBanner()

            Toggle(isOn: $acknowledgedDisclaimer) {
                Text("I understand TBScan is a screening tool, not a diagnostic device, and results must be confirmed by a qualified healthcare professional.")
                    .font(.caption)
            }
            .tint(AppColor.primaryNavy)

            Spacer()
            PrimaryButton(title: "Continue",
                          enabled: acknowledgedDisclaimer) {
                withAnimation { step = 3 }
            }
            Spacer().frame(height: 40)
        }
        .padding(AppLayout.screenMargin)
    }

    private func guideRow(_ icon: String, _ text: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon).font(.title2)
                .foregroundColor(AppColor.primaryNavy).frame(width: 40)
            Text(text).font(.body).foregroundColor(AppColor.textPrimary)
        }
    }

    // MARK: Step 4 — Security

    private var securitySetup: some View {
        VStack(spacing: 16) {
            Spacer().frame(height: 20)
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 56))
                .foregroundColor(AppColor.primaryNavy)
            Text("Secure the app").font(.title2).fontWeight(.bold)
            Text(pinPhase == .set
                 ? "Choose a 4-digit PIN. You'll use this to unlock TBScan."
                 : "Re-enter your PIN to confirm.")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundColor(pinError ? AppColor.riskRefer : AppColor.textSecondary)
                .padding(.horizontal)

            PINKeypadView(
                pin: pinPhase == .set ? $setPin : $confirmPin,
                length: pinLength,
                errored: pinError
            )
            .onChange(of: setPin) { handleSetChange($0) }
            .onChange(of: confirmPin) { handleConfirmChange($0) }

            if auth.availableBiometry != .none && pinPhase == .set {
                Toggle(isOn: $enableBiometric) {
                    Label("Enable \(auth.availableBiometry.label)",
                          systemImage: auth.availableBiometry.icon)
                        .font(.subheadline)
                }
                .tint(AppColor.primaryNavy)
                .padding(.horizontal)
            }

            Spacer()
        }
        .padding(AppLayout.screenMargin)
    }

    private func handleSetChange(_ value: String) {
        pinError = false
        if value.count == pinLength {
            // Move to confirm phase.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                pinPhase = .confirm
            }
        }
    }

    private func handleConfirmChange(_ value: String) {
        pinError = false
        if value.count == pinLength {
            if setPin == confirmPin {
                finish()
            } else {
                UINotificationFeedbackGenerator().notificationOccurred(.error)
                pinError = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    setPin = ""
                    confirmPin = ""
                    pinPhase = .set
                }
            }
        }
    }

    private func finish() {
        auth.setPIN(setPin)
        auth.biometricEnabled = enableBiometric && auth.availableBiometry != .none
        auth.unlock()
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        hasCompletedOnboarding = true
    }
}
