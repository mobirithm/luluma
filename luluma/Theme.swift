import SwiftUI

struct AppColors {
    static let nightIndigo = Color(red: 0.06, green: 0.09, blue: 0.20)
    static let nightPurple = Color(red: 0.14, green: 0.10, blue: 0.28)
    static let lavender = Color(red: 0.78, green: 0.73, blue: 0.95)
    static let skyBlue = Color(red: 0.70, green: 0.85, blue: 1.00)
    static let softPink = Color(red: 1.00, green: 0.80, blue: 0.88)
    static let mint = Color(red: 0.75, green: 0.95, blue: 0.86)
    static let cream = Color(red: 1.00, green: 0.98, blue: 0.95)
    static let textOnDark = Color.white.opacity(0.96)
    static let textOnLight = Color.black.opacity(0.8)
}

struct AppGradients {
    static let dreamyNight = LinearGradient(
        gradient: Gradient(colors: [AppColors.nightIndigo, AppColors.nightPurple]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static func pastel(_ c1: Color, _ c2: Color) -> LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [c1, c2]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

enum DS { // Design System constants
    enum Spacing {
        static let xs: CGFloat = 4
        static let s: CGFloat = 6
        static let m: CGFloat = 10
        static let l: CGFloat = 14
        static let xl: CGFloat = 18
    }
    enum Radius {
        static let s: CGFloat = 8
        static let m: CGFloat = 14
        static let l: CGFloat = 18
        static let xl: CGFloat = 22
    }
}

// Typography
struct TitleLarge: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.system(size: 26, weight: .bold, design: .rounded))
            .foregroundStyle(AppColors.lavender)
    }
}

struct SectionTitle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.system(size: 20, weight: .bold, design: .rounded))
        .foregroundStyle(Color.primary)
    }
}

struct Subtitle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.system(size: 18, weight: .semibold, design: .rounded))
            .foregroundStyle(Color.primary)
    }
}

struct BodyText: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.system(.body, design: .rounded))
            .foregroundStyle(Color.secondary)
    }
}

extension Text {
    func titleLargeStyle() -> some View { modifier(TitleLarge()) }
    func sectionTitleStyle() -> some View { modifier(SectionTitle()) }
    func subtitleStyle() -> some View { modifier(Subtitle()) }
    func bodyStyle() -> some View { modifier(BodyText()) }
}

private struct SoftCardBackground: ViewModifier {
    @Environment(\.colorScheme) private var scheme
    let cornerRadius: CGFloat
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(scheme == .dark ? Color.white.opacity(0.08) : Color.black.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(scheme == .dark ? Color.white.opacity(0.12) : Color.black.opacity(0.10))
            )
    }
}

struct LargeRoundedButtonStyle: ButtonStyle {
    @Environment(\.colorScheme) private var scheme
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold, design: .rounded))
            .foregroundColor(Color.primary)
            .padding(.vertical, DS.Spacing.m)
            .padding(.horizontal, DS.Spacing.l)
            .background(
                RoundedRectangle(cornerRadius: DS.Radius.m, style: .continuous)
                    .fill(scheme == .dark ? Color.white.opacity(0.12) : AppColors.cream)
                    .shadow(color: Color.black.opacity(scheme == .dark ? 0.25 : 0.08), radius: scheme == .dark ? 2 : 6, x: 0, y: scheme == .dark ? 1 : 3)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.8), value: configuration.isPressed)
    }
}

extension View {
    func cardShadow() -> some View {
        shadow(color: Color.black.opacity(0.10), radius: 16, x: 0, y: 8)
    }

    func softCardBackground(cornerRadius: CGFloat = DS.Radius.m) -> some View {
        modifier(SoftCardBackground(cornerRadius: cornerRadius))
    }
}

struct PrimaryActionButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .labelStyle(.titleAndIcon)
        }
        .buttonStyle(LargeRoundedButtonStyle())
    }
}

// Shared components
struct HeaderRow: View {
    let iconSystemName: String
    let iconColor: Color
    let title: String
    var trailing: AnyView? = nil

    var body: some View {
        HStack {
            Image(systemName: iconSystemName)
                .foregroundStyle(iconColor)
            Text(title)
                .sectionTitleStyle()
            Spacer()
            if let trailing { trailing }
        }
    }
}

struct SearchField: View {
    @Binding var text: String
    var placeholder: String = "Search stories"

    var body: some View {
        HStack(spacing: DS.Spacing.s) {
            Image(systemName: "magnifyingglass").foregroundStyle(Color.secondary)
            TextField(placeholder, text: $text)
                .textFieldStyle(.plain)
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundColor(Color.primary)
        }
        .padding(.horizontal, DS.Spacing.m)
        .padding(.vertical, DS.Spacing.s)
        .background(RoundedRectangle(cornerRadius: DS.Radius.m, style: .continuous).fill(Color.primary.opacity(0.06)))
        .overlay(RoundedRectangle(cornerRadius: DS.Radius.m, style: .continuous).strokeBorder(Color.primary.opacity(0.10)))
    }
}

struct StoryRow: View {
    @EnvironmentObject private var state: AppState
    let story: Story

    var body: some View {
        HStack(spacing: DS.Spacing.m) {
            RoundedRectangle(cornerRadius: DS.Radius.m, style: .continuous)
                .fill(story.gradient)
                .frame(width: 64, height: 64)
                .overlay(Image(systemName: story.iconName).foregroundStyle(AppColors.textOnLight.opacity(0.9)))
                .cardShadow()

            VStack(alignment: .leading, spacing: DS.Spacing.xs) {
                Text(story.title)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.primary)
                Text(story.subtitle)
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundStyle(Color.secondary)
            }
            Spacer()
            Button(action: { state.toggleFavorite(story) }) {
                Image(systemName: state.isFavorite(story) ? "heart.fill" : "heart")
                    .foregroundStyle(AppColors.softPink)
            }
            .buttonStyle(.plain)
        }
        .padding(DS.Spacing.m)
        .softCardBackground(cornerRadius: DS.Radius.m)
    }
}

extension String {
    var isBlank: Bool { trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
} 