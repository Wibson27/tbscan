//
//  AuthService.swift
//  tbscan
//
//  Owns app-lock state. PIN is stored as a SHA-256 hash in the Keychain.
//  Biometric (Face ID / Touch ID) is an opt-in convenience layered on top.
//

import Foundation
import LocalAuthentication
import CryptoKit
import SwiftUI

final class AuthService: ObservableObject {
    @Published var isLocked: Bool
    @Published var biometricEnabled: Bool {
        didSet { UserDefaults.standard.set(biometricEnabled, forKey: "biometricEnabled") }
    }

    init() {
        self.biometricEnabled = UserDefaults.standard.bool(forKey: "biometricEnabled")
        // Start locked iff a PIN has been previously set.
        self.isLocked = (Keychain.load() != nil)
    }

    // MARK: - PIN

    var isPINSet: Bool { Keychain.load() != nil }

    func setPIN(_ pin: String) {
        let hash = Self.hash(pin)
        Keychain.save(hash)
    }

    func verifyPIN(_ pin: String) -> Bool {
        guard let stored = Keychain.load() else { return false }
        return Self.hash(pin) == stored
    }

    func changePIN(current: String, new: String) -> Bool {
        guard verifyPIN(current) else { return false }
        setPIN(new)
        return true
    }

    private static func hash(_ pin: String) -> Data {
        Data(SHA256.hash(data: Data(pin.utf8)))
    }

    // MARK: - Biometric

    enum Biometry {
        case none, touchID, faceID
        var label: String {
            switch self {
            case .none: return "Biometrics"
            case .touchID: return "Touch ID"
            case .faceID: return "Face ID"
            }
        }
        var icon: String {
            switch self {
            case .none: return "lock"
            case .touchID: return "touchid"
            case .faceID: return "faceid"
            }
        }
    }

    var availableBiometry: Biometry {
        let ctx = LAContext()
        var err: NSError?
        guard ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &err) else {
            return .none
        }
        switch ctx.biometryType {
        case .faceID: return .faceID
        case .touchID: return .touchID
        default: return .none
        }
    }

    func tryBiometricUnlock() async -> Bool {
        guard biometricEnabled, availableBiometry != .none else { return false }
        let ctx = LAContext()
        ctx.localizedFallbackTitle = "Use PIN"
        return await withCheckedContinuation { cont in
            ctx.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics,
                               localizedReason: "Unlock TBScan to view screenings") { ok, _ in
                DispatchQueue.main.async {
                    if ok { self.isLocked = false }
                    cont.resume(returning: ok)
                }
            }
        }
    }

    // MARK: - Lock state

    func unlock() { isLocked = false }
    func lock() { if isPINSet { isLocked = true } }

    /// Wipe credentials — used by Settings "Clear All History" or by a "reset"
    /// flow if we ever ship one. Forces re-onboarding next launch.
    func reset() {
        Keychain.delete()
        biometricEnabled = false
        isLocked = false
    }
}
