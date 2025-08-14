import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            // Home → Library content
            LibraryView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Stories")
                }

            FavoritesView()
                .tabItem {
                    Image(systemName: "heart.fill")
                    Text("Favorites ❤️")
                }

            SettingsView()
                .tabItem {
                    Image(systemName: "gearshape.fill")
                    Text("Settings & Calm")
                }
        }
        .tint(AppColors.skyBlue)
    }
}

// LibraryView moved to its own file.

// FavoritesView moved to its own file.

// SettingsView moved to its own file.

#Preview {
    MainTabView()
} 