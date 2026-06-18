//
//  LockView.swift
//  tbscan
//
//  App-lock screen. Auto-attempts biometric unlock on appear if enabled;
//  otherwise the user enters their 4-digit PIN.
//

import SwiftUI

struct LockView: View {
    @EnvironmentObject var auth: AuthService
    @State private var pin = ""
    @State private var errored = false
    @State private var attempts = 0

    private let pinLength = 4

    var body: some View {
        VStack(spacing: 28) {
            Spacer().frame(height: 20)

            Image(systemName: "lock.shield.fill")
                .font(.system(size: 56))
                .foregroundColor(AppColor.primaryNavy)

            VStack(spacing: 6) {
                Text("TBScan")
                    .font(.largeTitle).fontWeight(.bold)
                    .foregroundColor(AppColor.primaryNavy)
                Text(errored ? "Incorrect PIN — try again" : "Enter your PIN to unlock")
                    .font(.subheadline)
                    .foregroundColor(errored ? AppColor.riskRefer : AppColor.textSecondary)
            }

            PINKeypadView(pin: $pin, length: pinLength, errored: errored)
                .onChange(of: pin) { newValue in
                    errored = false
                    if newValue.count == pinLength { attempt() }
                }

            if auth.biometricEnabled, auth.availableBiometry != .none {
                Button {
                    Task { _ = await auth.tryBiometricUnlock() }
                } label: {
                    Label("Use \(auth.availableBiometry.label)",
                          systemImage: auth.availableBiometry.icon)
                        .font(.subheadline).fontWeight(.semibold)
                }
                .foregroundColor(AppColor.primaryNavy)
                .padding(.top, 8)
            }

            Spacer()
        }
        .padding(AppLayout.screenMargin)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColor.background.ignoresSafeArea())
        .task {
            // Try biometric automatically on entry.
            if auth.biometricEnabled, auth.availableBiometry != .none {
                _ = await auth.tryBiometricUnlock()
            }
        }
    }

    private func attempt() {
        if auth.verifyPIN(pin) {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            auth.unlock()
        } else {
            attempts += 1
            errored = true
            UINotificationFeedbackGenerator().notificationOccurred(.error)
            // Clear PIN so user can try again.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                pin = ""
            }
        }
    }
}
