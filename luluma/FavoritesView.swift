import SwiftUI

struct FavoritesView: View {
    @EnvironmentObject private var state: AppState

    private var favorites: [Story] { state.stories.filter { state.favoriteIds.contains($0.id) } }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.clear.ignoresSafeArea()

                VStack(spacing: DS.Spacing.m) {
                    HStack {
                        Image(systemName: "heart.circle.fill")
                            .foregroundStyle(AppColors.softPink)
                        Text("Favorites (most loved)").sectionTitleStyle()
                        Spacer()
                    }
                    .padding(.horizontal, DS.Spacing.l)

                    if favorites.isEmpty {
                        emptyState
                            .padding(.horizontal, DS.Spacing.l)
                    } else {
                        ScrollView {
                            LazyVStack(spacing: DS.Spacing.m) {
                                ForEach(favorites) { story in
                                    NavigationLink(destination: ReadStoryView(seedStory: story)) {
                                        StoryRow(story: story)
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(.horizontal, DS.Spacing.l)
                                .padding(.vertical, DS.Spacing.xs)
                            }
                        }
                    }
                }
                .padding(.top, DS.Spacing.l)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: DS.Spacing.m) {
            Image(systemName: "sparkles")
                .font(.system(size: 40))
                .foregroundStyle(AppColors.lavender)
            Text("No favorites yet — tap the heart on a story you love")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.primary)
            Text("Tap the heart on any story to save it here.")
                .font(.system(size: 14, design: .rounded))
                .foregroundStyle(Color.secondary)
        }
        .padding(DS.Spacing.xl)
        .frame(maxWidth: .infinity)
        .softCardBackground(cornerRadius: DS.Radius.l)
    }
}

#Preview {
    FavoritesView().environmentObject(AppState())
} 