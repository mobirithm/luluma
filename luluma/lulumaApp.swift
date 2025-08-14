//
//  lulumaApp.swift
//  luluma
//
//  Created by M. Eren Cantemür on 14.08.2025.
//

import SwiftUI
import Appwrite

@main
struct lulumaApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var auth = AppwriteAuthManager()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ZStack {
                (appState.useNightMode ? AppColors.nightIndigo : AppColors.cream)
                    .ignoresSafeArea()
                Group {
                    if auth.isAuthenticated {
                        MainTabView()
                            .environmentObject(appState)
                            .environmentObject(auth)
                    } else {
                        SignInView()
                            .environmentObject(auth)
                    }
                }
            }
            .preferredColorScheme(appState.useNightMode ? .dark : .light)
            .onAppear {
                auth.configure()
                Task { await auth.checkSession() }
            }
            .onOpenURL { url in
                if url.absoluteString.contains("appwrite-callback-") {
                    print("[Auth] Received callback URL: \(url.absoluteString)")
                    WebAuthComponent.handleIncomingCookie(from: url)
                    Task { await auth.checkSession() }
                }
            }
            .onChange(of: scenePhase) { oldPhase, newPhase in
                if newPhase == .active {
                    Task { await auth.checkSession() }
                }
            }
        }
    }
}
