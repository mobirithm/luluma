import SwiftUI

final class AppState: ObservableObject {
    @Published var stories: [Story]
    @Published var favoriteIds: Set<UUID>

    @Published var useNightMode: Bool
    @Published var preferredFontSize: CGFloat

    init() {
        self.stories = [
            Story(title: "Moonlit Forest", subtitle: "Owls and fireflies", gradient: AppGradients.pastel(AppColors.lavender, AppColors.skyBlue), iconName: "moon.stars.fill", options: nil),
            Story(title: "Sea of Stars", subtitle: "Whales who sing", gradient: AppGradients.pastel(AppColors.skyBlue, AppColors.mint), iconName: "sparkles", options: nil),
            Story(title: "Sleepy Dragon", subtitle: "A gentle friend", gradient: AppGradients.pastel(AppColors.softPink, AppColors.lavender), iconName: "flame.fill", options: nil),
            Story(title: "Cloud Castle", subtitle: "Pillow guardians", gradient: AppGradients.pastel(AppColors.mint, AppColors.softPink), iconName: "cloud.moon.fill", options: nil),
            Story(title: "Meadow Lullaby", subtitle: "Crickets and breeze", gradient: AppGradients.pastel(AppColors.mint, AppColors.skyBlue), iconName: "music.note", options: nil),
            Story(title: "Starlit Harbor", subtitle: "Boats at rest", gradient: AppGradients.pastel(AppColors.lavender, AppColors.softPink), iconName: "sailboat.fill", options: nil)
        ]
        self.favoriteIds = []
        self.useNightMode = true
        self.preferredFontSize = 18
    }

    func isFavorite(_ story: Story) -> Bool { favoriteIds.contains(story.id) }

    func toggleFavorite(_ story: Story) {
        if favoriteIds.contains(story.id) {
            favoriteIds.remove(story.id)
        } else {
            favoriteIds.insert(story.id)
        }
    }

    func addStory(title: String, subtitle: String, iconName: String, startColor: Color, endColor: Color, options: StoryOptions?) {
        let new = Story(title: title, subtitle: subtitle, gradient: AppGradients.pastel(startColor, endColor), iconName: iconName, options: options)
        stories.insert(new, at: 0)
    }
} 