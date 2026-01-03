import Foundation
import AuthenticationServices
import SwiftUI

// MARK: - User Model
struct OCCCUser: Codable {
    let id: String
    let email: String?
    let fullName: String?
    let isAnonymous: Bool

    static let anonymous = OCCCUser(id: "anonymous", email: nil, fullName: nil, isAnonymous: true)
}

// MARK: - Authentication Manager
@MainActor
class AuthenticationManager: NSObject, ObservableObject {
    @Published var currentUser: OCCCUser?
    @Published var isAuthenticated: Bool = false
    @Published var isLoading: Bool = false
    @Published var error: String?

    private let keychain = KeychainService.shared
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol = APIClient()) {
        self.apiClient = apiClient
        super.init()
        loadSavedUser()
    }

    // MARK: - Sign in with Apple
    func signInWithApple() {
        isLoading = true
        error = nil

        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.email, .fullName]

        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.performRequests()
    }

    // MARK: - Sign Out
    func signOut() {
        isLoading = true
        error = nil

        Task { @MainActor in
            defer { isLoading = false }

            do {
                let endpoint = AuthEndpoint(type: .logout)
                let _: EmptyResponse = try await apiClient.request(endpoint)
            } catch {
                print("AuthenticationManager: Logout request failed - \(error.localizedDescription)")
            }

            do {
                try await PushNotificationManager.shared.unregisterDevice()
            } catch {
                print("AuthenticationManager: Device unregistration failed - \(error.localizedDescription)")
            }

            AuthTokenManager.shared.clearTokens()
            currentUser = nil
            isAuthenticated = false
            try? keychain.delete(forKey: KeychainKeys.currentUser)
        }
    }

    // MARK: - Check Credential State
    func checkCredentialState() async {
        guard let user = currentUser, !user.isAnonymous else { return }

        do {
            let state = try await ASAuthorizationAppleIDProvider().credentialState(forUserID: user.id)

            switch state {
            case .authorized:
                break // User is still authorized
            case .revoked, .notFound:
                signOut()
            case .transferred:
                signOut() // User transferred to a different Apple ID
            default:
                break
            }
        } catch {
            print("Error checking credential state: \(error)")
        }
    }

    // MARK: - Private Helpers
    private func loadSavedUser() {
        do {
            if let user: OCCCUser = try keychain.get(forKey: KeychainKeys.currentUser),
               AuthTokenManager.shared.accessToken != nil {
                currentUser = user
                isAuthenticated = true
            }
        } catch {
            print("Error loading user from Keychain: \(error)")
        }
    }

    private func saveUser(_ user: OCCCUser) {
        do {
            try keychain.save(user, forKey: KeychainKeys.currentUser)
            currentUser = user
            isAuthenticated = true
        } catch {
            print("Error saving user to Keychain: \(error)")
            // Still set the user in memory even if Keychain fails
            currentUser = user
            isAuthenticated = true
        }
    }

    func handleAuthorization(_ authorization: ASAuthorization) {
        Task { @MainActor in
            await processAuthorization(authorization)
        }
    }

    private func processAuthorization(_ authorization: ASAuthorization) async {
        isLoading = true
        error = nil
        defer { isLoading = false }

        guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            error = "Invalid credentials received"
            return
        }

        let fullName: String? = {
            if let givenName = credential.fullName?.givenName,
               let familyName = credential.fullName?.familyName {
                return "\(givenName) \(familyName)"
            }
            return nil
        }()

        do {
            try await signInWithBackend(credential: credential, fullName: fullName)
        } catch {
            AuthTokenManager.shared.clearTokens()
            self.error = error.localizedDescription
        }
    }

    private func signInWithBackend(credential: ASAuthorizationAppleIDCredential, fullName: String?) async throws {
        guard let identityTokenData = credential.identityToken,
              let identityToken = String(data: identityTokenData, encoding: .utf8),
              let authCodeData = credential.authorizationCode,
              let authorizationCode = String(data: authCodeData, encoding: .utf8) else {
            throw AuthError.missingAppleCredentials
        }

        let endpoint = AuthEndpoint(
            type: .signInWithApple(identityToken: identityToken, authorizationCode: authorizationCode)
        )
        let response: AuthResponse = try await apiClient.request(endpoint)
        AuthTokenManager.shared.storeTokens(
            accessToken: response.accessToken,
            refreshToken: response.refreshToken,
            user: response.user
        )

        let user = OCCCUser(
            id: credential.user,
            email: credential.email ?? response.user.email,
            fullName: fullName ?? response.user.name,
            isAnonymous: false
        )
        saveUser(user)
    }

    enum AuthError: LocalizedError {
        case missingAppleCredentials

        var errorDescription: String? {
            switch self {
            case .missingAppleCredentials:
                return "Unable to verify Apple credentials. Please try again."
            }
        }
    }
}

// MARK: - ASAuthorizationControllerDelegate
extension AuthenticationManager: ASAuthorizationControllerDelegate {
    nonisolated func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        Task { @MainActor in
            await processAuthorization(authorization)
        }
    }

    nonisolated func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        Task { @MainActor in
            isLoading = false

            if let authError = error as? ASAuthorizationError {
                switch authError.code {
                case .canceled:
                    self.error = nil // User cancelled, no error needed
                case .failed:
                    self.error = "Authentication failed. Please try again."
                case .invalidResponse:
                    self.error = "Invalid response from Apple."
                case .notHandled:
                    self.error = "Authentication not handled."
                case .unknown:
                    self.error = "An unknown error occurred."
                case .notInteractive:
                    self.error = "Interactive sign-in required."
                default:
                    self.error = "An error occurred during sign in."
                }
            } else {
                self.error = error.localizedDescription
            }
        }
    }
}

// MARK: - Sign in with Apple Button View
struct SignInWithAppleButtonView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        SignInWithAppleButton(
            onRequest: { request in
                request.requestedScopes = [.email, .fullName]
            },
            onCompletion: { result in
                switch result {
                case .success(let authorization):
                    handleAuthorization(authorization)
                case .failure(let error):
                    authManager.error = error.localizedDescription
                }
            }
        )
        .signInWithAppleButtonStyle(colorScheme == .dark ? .white : .black)
        .frame(height: 50)
        .cornerRadius(12)
    }

    private func handleAuthorization(_ authorization: ASAuthorization) {
        authManager.handleAuthorization(authorization)
    }
}

// MARK: - Account View
struct AccountView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var showingSignOutAlert = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                if authManager.isAuthenticated, let user = authManager.currentUser {
                    // Signed In State
                    signedInView(user: user)
                } else {
                    // Sign In Prompt
                    signInPromptView
                }
            }
            .padding()
        }
        .navigationTitle("Account")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Sign Out", isPresented: $showingSignOutAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Sign Out", role: .destructive) {
                authManager.signOut()
            }
        } message: {
            Text("Are you sure you want to sign out? Your favorites and schedule will be saved locally.")
        }
    }

    private func signedInView(user: OCCCUser) -> some View {
        VStack(spacing: 24) {
            // Profile Header
            VStack(spacing: 12) {
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.occcNavy)

                if let name = user.fullName {
                    Text(name)
                        .font(.title2)
                        .fontWeight(.semibold)
                }

                if let email = user.email {
                    Text(email)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                HStack {
                    Image(systemName: "apple.logo")
                    Text("Signed in with Apple")
                }
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.occcLightGray)
                .cornerRadius(20)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)

            // Account Benefits
            VStack(alignment: .leading, spacing: 16) {
                Text("Account Benefits")
                    .font(.headline)

                BenefitRow(icon: "star.fill", title: "Sync Favorites", description: "Access your saved locations across devices")
                BenefitRow(icon: "calendar.badge.clock", title: "Schedule Sync", description: "Keep your event schedule in sync")
                BenefitRow(icon: "bell.fill", title: "Personalized Alerts", description: "Get notifications for your saved events")
                BenefitRow(icon: "icloud.fill", title: "Cloud Backup", description: "Your data is securely backed up")
            }
            .padding()
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)

            // Sign Out Button
            Button {
                showingSignOutAlert = true
            } label: {
                HStack {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                    Text("Sign Out")
                }
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.red)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.red.opacity(0.1))
                .cornerRadius(12)
            }
        }
    }

    private var signInPromptView: some View {
        VStack(spacing: 24) {
            // Header
            VStack(spacing: 16) {
                Image(systemName: "person.crop.circle.badge.plus")
                    .font(.system(size: 70))
                    .foregroundColor(.occcNavy)

                Text("Sign In to OCCC")
                    .font(.title2)
                    .fontWeight(.bold)

                Text("Create an account to save your favorites, schedule, and preferences across all your devices.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()

            // Benefits List
            VStack(alignment: .leading, spacing: 16) {
                BenefitRow(icon: "star.fill", title: "Save Favorites", description: "Bookmark locations, events, and exhibitors")
                BenefitRow(icon: "calendar", title: "Personal Schedule", description: "Build your custom event schedule")
                BenefitRow(icon: "bell.badge", title: "Event Reminders", description: "Get notified before your saved events")
                BenefitRow(icon: "icloud", title: "Sync Across Devices", description: "Access your data on all your Apple devices")
            }
            .padding()
            .background(Color.occcLightGray)
            .cornerRadius(16)

            // Sign in with Apple Button
            SignInWithAppleButtonView()
                .padding(.horizontal)

            // Privacy Note
            VStack(spacing: 8) {
                HStack {
                    Image(systemName: "lock.shield.fill")
                        .foregroundColor(.green)
                    Text("Privacy Protected")
                        .font(.caption)
                        .fontWeight(.medium)
                }

                Text("Sign in with Apple keeps your information private. You can choose to hide your email address.")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()

            // Continue as Guest
            Button {
                // Just dismiss - user can use app without signing in
            } label: {
                Text("Continue as Guest")
                    .font(.subheadline)
                    .foregroundColor(.occcCoral)
            }

            // Error Display
            if let error = authManager.error {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(8)
            }
        }
    }
}

struct BenefitRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.occcCoral)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}
