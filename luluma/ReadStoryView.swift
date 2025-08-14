import SwiftUI

struct ReadStoryView: View {
    let seedStory: Story

    @EnvironmentObject private var appState: AppState
    @State private var isLoading: Bool = true
    @State private var story: GeneratedStory? = nil
    @State private var fontSize: CGFloat = 18
    @State private var lineSpacing: CGFloat = 8 // kept adjustable in code for later use; no UI controls now


    private let service = AIStoryService()

    var body: some View {
        ZStack {
            Color(.systemBackground)
                .ignoresSafeArea()

            if isLoading {
                loadingView
            } else if let story {
                content(for: story)
            } else {
                errorView
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                HStack(spacing: DS.Spacing.s) {
                    Image(systemName: seedStory.iconName)
                        .foregroundStyle(AppColors.lavender)
                    Text(seedStory.title)
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                }
            }
        }
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarBackground(Color(.systemBackground), for: .navigationBar)
        .task { await generate() }
    }

    private var loadingView: some View {
        VStack(spacing: DS.Spacing.l) {
            Spacer()

            AnimatedIconsLoadingView()
                .frame(height: 220)
                .padding(.horizontal, DS.Spacing.l)

            Text("Creating your dreamy story…")
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundStyle(Color.primary)
                .opacity(loadingPulse ? 1.0 : 0.4)
                .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: loadingPulse)

            Spacer()
        }
        .onAppear { loadingPulse = true }
    }

    @State private var loadingPulse: Bool = false

    private func content(for story: GeneratedStory) -> some View {
        VStack(spacing: 0) {
            ScrollView(.vertical, showsIndicators: true) {
                VStack(alignment: .leading, spacing: DS.Spacing.m) {
                    GeneratedImageView(seed: "cover-\(seedStory.iconName)")
                        .frame(height: 220)
                        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.l, style: .continuous))
                        .padding(.horizontal, DS.Spacing.l)

                    Text(story.text)
                        .font(.system(size: fontSize, weight: .regular, design: .rounded))
                        .lineSpacing(lineSpacing)
                        .foregroundStyle(Color.primary)
                        .padding(.horizontal, DS.Spacing.l)
                }
                .padding(.vertical, DS.Spacing.m)
            }
        }
    }

    private var errorView: some View {
        VStack(spacing: DS.Spacing.m) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 44))
                .foregroundStyle(AppColors.softPink)
            Text("Couldn’t create the story.")
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundStyle(AppColors.textOnDark)
            PrimaryActionButton(title: "Try Again", systemImage: "arrow.clockwise") {
                Task { await generate() }
            }
        }
        .padding()
    }

    private func generate() async {
        isLoading = true
        defer { isLoading = false }
        do { story = try await service.generateStory(from: seedStory) }
        catch { story = nil }
    }
}

private struct AnimatedIconsLoadingView: View {
    @Environment(\.colorScheme) private var scheme
    @State private var animateA: Bool = false
    @State private var animateB: Bool = false
    @State private var animateC: Bool = false

    var body: some View {
        ZStack {
            // Floating icons
            Image(systemName: "moon.stars.fill")
                .symbolRenderingMode(.palette)
                .foregroundStyle(scheme == .dark ? .white : .black, AppColors.lavender)
                .font(.system(size: 52))
                .offset(y: animateA ? -10 : 10)
                .rotationEffect(.degrees(animateA ? 6 : -6))
                .animation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true), value: animateA)

            Image(systemName: "book.fill")
                .font(.system(size: 44))
                .foregroundStyle(scheme == .dark ? Color.white.opacity(0.9) : Color.black.opacity(0.85))
                .offset(x: animateB ? -30 : -10, y: animateB ? 12 : -12)
                .rotationEffect(.degrees(animateB ? -8 : 8))
                .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: animateB)

            Image(systemName: "wand.and.stars")
                .font(.system(size: 38))
                .foregroundStyle(AppColors.skyBlue)
                .offset(x: animateC ? 36 : 6, y: animateC ? -16 : 10)
                .rotationEffect(.degrees(animateC ? 12 : -12))
                .animation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true), value: animateC)

            Image(systemName: "cloud.moon.fill")
                .font(.system(size: 40))
                .foregroundStyle(AppColors.mint)
                .offset(x: animateA ? -56 : -44, y: animateA ? 24 : 12)
                .animation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true), value: animateA)

            Image(systemName: "sparkles")
                .font(.system(size: 34))
                .foregroundStyle(AppColors.softPink)
                .offset(x: animateB ? 58 : 40, y: animateB ? 20 : -8)
                .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: animateB)
        }
        .onAppear {
            animateA = true
            animateB = true
            animateC = true
        }
    }
}

private struct GeneratedImageView: View {
    let seed: String

    @State private var phase: CGFloat = 0
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ZStack {
            (scheme == .dark ? AppColors.nightIndigo : AppColors.cream)
            Image(systemName: representativeSymbol(for: seed))
                .font(.system(size: 56))
                .foregroundStyle(AppColors.cream.opacity(0.95))
                .scaleEffect(1 + 0.02 * sin(phase))
                .animation(.easeInOut(duration: 2.5), value: phase)
        }
        .onAppear { animate() }
        .accessibilityLabel("Generated illustration")
    }

    private func representativeSymbol(for: String) -> String { "sparkles" }

    private func animate() {
        withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
            phase = .pi
        }
    }
}

#Preview {
    NavigationStack {
        ReadStoryView(seedStory: Story(title: "Moonlit Forest", subtitle: "", gradient: AppGradients.pastel(AppColors.lavender, AppColors.skyBlue), iconName: "moon.stars.fill", options: nil))
            .environmentObject(AppState())
    }
} 
