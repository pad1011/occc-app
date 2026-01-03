import Foundation
import AuthenticationServices
import SwiftUI

// MARK: - User Model
struct OCCCUser: Codable, Sendable {
    let id: String
    let email: String?
    let fullName: String?
    let isAnonymous: Bool
    let appleUserId: String?

    static let anonymous = OCCCUser(id: "anonymous", email: nil, fullName: nil, isAnonymous: true, appleUserId: nil)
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
    private let userRepository: UserRepositoryProtocol

    init(
        apiClient: APIClientProtocol = APIClient(),
        userRepository: UserRepositoryProtocol? = nil
    ) {
        self.apiClient = apiClient
        self.userRepository = userRepository ?? UserRepository(apiClient: apiClient)
        super.init()
        loadSavedUser()
    }

    // MARK: - Sign in with Apple
    func signInWithApple() {
        isLoading = true
        error = nil

        guard AppEnvironment.authEnabled else {
            isLoading = false
            error = "Sign-in is currently unavailable. Please try again later."
            return
        }

        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.email, .fullName]

        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.performRequests()
    }

    // MARK: - Sign Out
    func signOut() {
        Task { @MainActor in
            await performLogout()
        }
    }

    // MARK: - Check Credential State
    func checkCredentialState() async {
        guard let user = currentUser, !user.isAnonymous, let appleUserId = user.appleUserId else { return }

        do {
            let state = try await ASAuthorizationAppleIDProvider().credentialState(forUserID: appleUserId)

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

    // MARK: - Profile Refresh
    func refreshCurrentUserIfNeeded() async {
        guard AppEnvironment.authEnabled, isAuthenticated, !AppConfig.isDemoMode else { return }

        do {
            let profile = try await userRepository.fetchCurrentUser()
            let updatedUser = OCCCUser(
                id: profile.id,
                email: profile.email,
                fullName: profile.fullName,
                isAnonymous: false,
                appleUserId: currentUser?.appleUserId
            )
            saveUser(updatedUser)
        } catch {
            // Keep local profile if refresh fails.
        }
    }

    // MARK: - Private Helpers
    private func loadSavedUser() {
        do {
            if let user: OCCCUser = try keychain.get(forKey: KeychainKeys.currentUser) {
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

    private func performLogout() async {
        do {
            let endpoint = AuthEndpoint(type: .logout)
            let _: EmptyResponse = try await apiClient.request(endpoint)
        } catch {
            // Ignore logout errors; we still clear local state.
        }

        do {
            try await PushNotificationManager.shared.unregisterDevice()
        } catch {
            // Ignore device unregistration errors; local state still clears.
        }

        AuthTokenManager.shared.clearTokens()
        currentUser = nil
        isAuthenticated = false
        try? keychain.delete(forKey: KeychainKeys.currentUser)
    }

    func processAppleCredential(_ credential: ASAuthorizationAppleIDCredential) async {
        isLoading = true
        error = nil

        let fullName: String? = {
            if let givenName = credential.fullName?.givenName,
               let familyName = credential.fullName?.familyName {
                return "\(givenName) \(familyName)"
            }
            return nil
        }()

        let identityToken = credential.identityToken.flatMap { String(data: $0, encoding: .utf8) }
        let authorizationCode = credential.authorizationCode.flatMap { String(data: $0, encoding: .utf8) }

        if AppConfig.isDemoMode {
            let user = OCCCUser(
                id: credential.user,
                email: credential.email,
                fullName: fullName,
                isAnonymous: false,
                appleUserId: credential.user
            )
            saveUser(user)
            isLoading = false
            return
        }

        guard let identityToken, let authorizationCode else {
            error = "Sign in failed. Please try again."
            isLoading = false
            return
        }

        do {
            let endpoint = AuthEndpoint(
                type: .signInWithApple(identityToken: identityToken, authorizationCode: authorizationCode)
            )
            let response: AuthResponse = try await apiClient.request(endpoint)
            AuthTokenManager.shared.storeTokens(
                accessToken: response.accessToken,
                refreshToken: response.refreshToken,
                user: response.user
            )

            let resolvedName = response.user.name ?? fullName
            let user = OCCCUser(
                id: response.user.id,
                email: response.user.email ?? credential.email,
                fullName: resolvedName,
                isAnonymous: false,
                appleUserId: credential.user
            )
            saveUser(user)
            isLoading = false
        } catch {
            isLoading = false
            self.error = "Unable to sign in. Please try again."
        }
    }
}

// MARK: - ASAuthorizationControllerDelegate
extension AuthenticationManager: ASAuthorizationControllerDelegate {
    nonisolated func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        Task { @MainActor in
            guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else {
                error = "Invalid credentials received"
                return
            }
            await processAppleCredential(credential)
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
        guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            return
        }
        Task { @MainActor in
            await authManager.processAppleCredential(credential)
        }
    }
}

// MARK: - Account View
struct AccountView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var showingSignOutAlert = false
    private var isAuthEnabled: Bool { AppEnvironment.authEnabled }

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

            if !isAuthEnabled {
                Text("Sign-in is currently unavailable. You can continue as a guest.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            // Sign in with Apple Button
            SignInWithAppleButtonView()
                .padding(.horizontal)
                .disabled(!isAuthEnabled)
                .opacity(isAuthEnabled ? 1 : 0.5)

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
