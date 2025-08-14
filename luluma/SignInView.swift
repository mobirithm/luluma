import SwiftUI

struct SignInView: View {
    @EnvironmentObject private var auth: AppwriteAuthManager

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "moon.stars.fill")
                .font(.system(size: 56))
                .foregroundStyle(AppColors.lavender)
            Text("Welcome to Luluma")
                .font(.system(size: 22, weight: .bold, design: .rounded))
            Text("A calm place for bedtime stories.")
                .font(.system(size: 16, design: .rounded))
                .foregroundStyle(.secondary)

            Spacer()

            Button {
                Task {
                    await auth.signInWithApple()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "applelogo")
                    Text("Continue with Apple")
                }
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .padding()
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.primary.opacity(0.08)))
            }
            .padding(.horizontal)

            if let err = auth.errorMessage {
                Text(err).foregroundStyle(.red).font(.footnote).padding(.horizontal)
            }

            Spacer(minLength: 30)
        }
    }
}

#Preview {
    SignInView().environmentObject(AppwriteAuthManager())
} 
