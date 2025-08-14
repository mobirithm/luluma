import Foundation
import SwiftUI
import Appwrite
import AppwriteEnums

@MainActor
final class AppwriteAuthManager: ObservableObject {
	@Published var isAuthenticated: Bool = false
	@Published var errorMessage: String? = nil

	private var client: Client?
	private var account: Account?

	func configure() {
		guard let cfg = AppwriteConfig.resolve() else { errorMessage = "Missing AppwriteConfig"; return }
		let c = Client()
			.setEndpoint("\(cfg.endpoint)")
			.setProject(cfg.projectId)
		self.client = c
		self.account = Account(c)
	}

	func checkSession() async {
		guard let account else { errorMessage = "Account not configured"; return }
		do {
			_ = try await account.get()
			isAuthenticated = true
			errorMessage = nil
		} catch {
			isAuthenticated = false
			errorMessage = (error as NSError).localizedDescription
		}
	}

	func signInWithApple() async {
		guard let account else { errorMessage = "Missing Appwrite config"; return }
		do {
			_ = try await account.createOAuth2Session(provider: .apple)
			// On return to the app, attempt to verify session immediately
			errorMessage = nil
			await checkSession()
		} catch {
			errorMessage = error.localizedDescription
			isAuthenticated = false
		}
	}

	func signOut() async {
		guard let account else { return }
		do {
			_ = try await account.deleteSession(sessionId: "current")
			isAuthenticated = false
			errorMessage = nil
		} catch {
			errorMessage = error.localizedDescription
		}
	}
} 