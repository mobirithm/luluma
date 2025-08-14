//
//  lulumaApp.swift
//  luluma
//
//  Created by M. Eren Cantemür on 14.08.2025.
//

import SwiftUI

@main
struct lulumaApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ZStack {
                (appState.useNightMode ? AppColors.nightIndigo : AppColors.cream)
                    .ignoresSafeArea()
                MainTabView()
                    .environmentObject(appState)
            }
            .preferredColorScheme(appState.useNightMode ? .dark : .light)
        }
    }
}
