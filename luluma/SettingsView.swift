import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var state: AppState
    @EnvironmentObject private var auth: AppwriteAuthManager
    @State private var sleepMinutes: Double = 20

    var body: some View {
        NavigationStack {
            ZStack {
                Color.clear.ignoresSafeArea()

                VStack(spacing: DS.Spacing.l) {
                    header
                    VStack(spacing: DS.Spacing.m) {
                        ToggleRow(title: "Night Mode (softer on little eyes)", systemImage: "moon.stars.fill", isOn: $state.useNightMode)
                        FontRow(value: $state.preferredFontSize)
                        TimerRow(minutes: $sleepMinutes)
                    }
                    .padding(.horizontal, DS.Spacing.l)

                    Button {
                        Task { await auth.signOut() }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                            Text("Sign out")
                        }
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(RoundedRectangle(cornerRadius: DS.Radius.m, style: .continuous).fill(Color.primary.opacity(0.08)))
                    }
                    .padding(.horizontal, DS.Spacing.l)
                    .padding(.top, DS.Spacing.s)
                }
                .padding(.top, DS.Spacing.l)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
        }
    }

    private var header: some View {
        HStack {
            Image(systemName: "gearshape.2.fill")
                .foregroundStyle(AppColors.mint)
            Text("Settings for calmer nights").sectionTitleStyle()
            Spacer()
        }
        .padding(.horizontal, DS.Spacing.l)
    }
}

private struct ToggleRow: View {
    let title: String
    let systemImage: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: DS.Spacing.m) {
            Image(systemName: systemImage)
                .foregroundStyle(AppColors.lavender)
            Toggle(isOn: $isOn) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.primary)
            }
            .tint(AppColors.skyBlue)
        }
        .padding(DS.Spacing.m)
        .softCardBackground(cornerRadius: DS.Radius.m)
    }
}

private struct FontRow: View {
    @Binding var value: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.s) {
            HStack(spacing: DS.Spacing.m) {
                Image(systemName: "textformat.size")
                    .foregroundStyle(AppColors.lavender)
                Text("Preferred reading size")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.primary)
            }
            Slider(value: Binding(get: { Double(value) }, set: { value = CGFloat($0) }), in: 14...28, step: 1)
                .tint(AppColors.skyBlue)
        }
        .padding(DS.Spacing.m)
        .softCardBackground(cornerRadius: DS.Radius.m)
    }
}

private struct TimerRow: View {
    @Binding var minutes: Double

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.s) {
            HStack(spacing: DS.Spacing.m) {
                Image(systemName: "moon.zzz.fill")
                    .foregroundStyle(AppColors.lavender)
                Text("Sleep timer")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.primary)
                Spacer()
                Text("\(Int(minutes)) min")
                    .font(.system(size: 14, design: .rounded))
                    .foregroundStyle(Color.secondary)
            }
            Slider(value: $minutes, in: 5...60, step: 5)
                .tint(AppColors.skyBlue)
        }
        .padding(DS.Spacing.m)
        .softCardBackground(cornerRadius: DS.Radius.m)
    }
}

#Preview {
    SettingsView().environmentObject(AppState())
} 