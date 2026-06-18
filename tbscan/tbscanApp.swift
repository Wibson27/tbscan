//
//  tbscanApp.swift
//  tbscan
//

import SwiftUI

@main
struct tbscanApp: App {
    @StateObject private var auth = AuthService()
    private let persistence = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(auth)
                .environment(\.managedObjectContext, persistence.container.viewContext)
                .preferredColorScheme(.light)   // Medical app: consistent rendering.
        }
    }
}

/// Routes between onboarding, lock screen, and the main tab UI based on auth
/// state. Locks the app on background so a misplaced phone doesn't expose
/// patient data.
struct RootView: View {
    @AppStorage(AppStorageKey.hasCompletedOnboarding) private var hasCompletedOnboarding = false
    @EnvironmentObject private var auth: AuthService
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            if !hasCompletedOnboarding {
                OnboardingView()
            } else if auth.isPINSet && auth.isLocked {
                LockView()
            } else {
                MainTabView()
            }
        }
        .onChange(of: scenePhase) { phase in
            if phase == .background { auth.lock() }
        }
    }
}
