import Foundation
import Combine
import AuthenticationServices

enum AppAuthState {
    case loading
    case authenticated
    case unauthenticated
    case guest
}

enum AuthProvider {
    case apple
    case google
    case facebook
    case email
}

@MainActor
class AuthViewModel: ObservableObject {
    @Published var authState: AppAuthState = .unauthenticated
    @Published var userName: String?
    @Published var isLoading = false
    @Published var errorMessage: String?

    // Email auth form state
    @Published var emailInput = ""
    @Published var passwordInput = ""
    @Published var nameInput = ""
    @Published var isSignUpMode = false

    // Sheet presentation
    @Published var showEmailSheet = false

    // MARK: - Apple Sign-In

    func signInWithApple(result: Result<ASAuthorization, Error>) {
        isLoading = true
        errorMessage = nil

        switch result {
        case .success(let authorization):
            if let credential = authorization.credential as? ASAuthorizationAppleIDCredential {
                if let fullName = credential.fullName {
                    userName = [fullName.givenName, fullName.familyName]
                        .compactMap { $0 }
                        .joined(separator: " ")
                }
                // TODO: Exchange credential.identityToken with Convex Auth
                // let tokenData = credential.identityToken
                // let token = String(data: tokenData!, encoding: .utf8)
                // Call convex signIn with provider: "apple" and token
                authState = .authenticated
            }
        case .failure(let error):
            errorMessage = "Apple Sign-In failed: \(error.localizedDescription)"
            print("Sign in with Apple failed: \(error)")
        }

        isLoading = false
    }

    // MARK: - Google Sign-In

    func signInWithGoogle() {
        isLoading = true
        errorMessage = nil

        // TODO: Requires GoogleSignIn SDK added via SPM
        // 1. Add `GoogleSignIn-iOS` package in Xcode
        // 2. Import GoogleSignIn
        // 3. Call GIDSignIn.sharedInstance.signIn(withPresenting:) to get idToken
        // 4. Exchange idToken with Convex Auth (provider: "google")

        // Placeholder until SDK is integrated:
        errorMessage = "Google Sign-In requires the GoogleSignIn SDK. Add it via SPM."
        isLoading = false
    }

    // MARK: - Facebook Sign-In

    func signInWithFacebook() {
        isLoading = true
        errorMessage = nil

        // TODO: Requires facebook-ios-sdk added via SPM
        // 1. Add `facebook-ios-sdk` package in Xcode
        // 2. Import FacebookLogin
        // 3. Use LoginManager to get accessToken
        // 4. Exchange accessToken with Convex Auth (provider: "facebook")

        // Placeholder until SDK is integrated:
        errorMessage = "Facebook Sign-In requires the Facebook SDK. Add it via SPM."
        isLoading = false
    }

    // MARK: - Email/Password Auth

    func signInWithEmail() {
        guard validateEmailForm() else { return }

        isLoading = true
        errorMessage = nil

        // TODO: Call Convex Auth Password provider
        // convex.action("auth:signIn", args: ["provider": "password", "email": emailInput, "password": passwordInput])
        // For sign-up, also pass "name": nameInput and "flow": "signUp"

        // Placeholder until Convex client auth is wired:
        if isSignUpMode {
            userName = nameInput.isEmpty ? nil : nameInput
        }
        authState = .authenticated
        showEmailSheet = false
        clearEmailForm()
        isLoading = false
    }

    // MARK: - Guest

    func continueAsGuest() {
        authState = .guest
    }

    // MARK: - Sign Out

    func signOut() {
        authState = .unauthenticated
        userName = nil
        clearEmailForm()
    }

    // MARK: - Helpers

    private func validateEmailForm() -> Bool {
        if emailInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errorMessage = "Please enter your email address."
            return false
        }
        if passwordInput.count < 6 {
            errorMessage = "Password must be at least 6 characters."
            return false
        }
        if isSignUpMode && nameInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errorMessage = "Please enter your name."
            return false
        }
        return true
    }

    private func clearEmailForm() {
        emailInput = ""
        passwordInput = ""
        nameInput = ""
        isSignUpMode = false
    }

    // MARK: - OAuth URL Handling

    func handleOpenURL(_ url: URL) {
        // Handle OAuth callbacks for Google/Facebook
        // Google: GIDSignIn.sharedInstance.handle(url)
        // Facebook: ApplicationDelegate.shared.application(app, open: url, ...)
        print("OAuth callback URL: \(url)")
    }
}
