import SwiftUI
import AuthenticationServices

struct WelcomeView: View {
    @EnvironmentObject var authVM: AuthViewModel

    var body: some View {
        ZStack {
            VStack(spacing: 32) {
                Spacer()

                // Logo & Branding
                VStack(spacing: 16) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(Color.chooseuBlue)

                    HStack(spacing: 0) {
                        Text("Choose")
                            .font(.system(size: 42, weight: .bold))
                            .foregroundColor(.primary)
                        Text("U")
                            .font(.system(size: 42, weight: .bold))
                            .foregroundColor(.chooseuBlue)
                    }

                    Text("Make better decisions,\npersonalized to you.")
                        .font(.title3)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }

                // Feature highlights
                VStack(alignment: .leading, spacing: 12) {
                    FeatureRow(icon: "scale.3d", text: "Weigh trade-offs objectively")
                    FeatureRow(icon: "brain.head.profile", text: "AI learns your preferences")
                    FeatureRow(icon: "chart.bar.fill", text: "Track patterns over time")
                }
                .padding(.horizontal, 40)

                Spacer()

                // Auth buttons
                VStack(spacing: 12) {
                    // Apple
                    SignInWithAppleButton(.signIn) { request in
                        request.requestedScopes = [.fullName, .email]
                    } onCompletion: { result in
                        authVM.signInWithApple(result: result)
                    }
                    .signInWithAppleButtonStyle(.black)
                    .frame(height: 50)
                    .cornerRadius(12)

                    // Google
                    Button {
                        authVM.signInWithGoogle()
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "g.circle.fill")
                                .font(.title2)
                            Text("Continue with Google")
                                .font(.body.weight(.semibold))
                        }
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(Color(.systemBackground))
                        .foregroundColor(.primary)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(.separator), lineWidth: 1)
                        )
                    }

                    // Facebook
                    Button {
                        authVM.signInWithFacebook()
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "f.circle.fill")
                                .font(.title2)
                            Text("Continue with Facebook")
                                .font(.body.weight(.semibold))
                        }
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(Color(red: 0.09, green: 0.47, blue: 0.95))
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }

                    // Divider
                    HStack {
                        Rectangle()
                            .fill(Color(.separator))
                            .frame(height: 1)
                        Text("or")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                        Rectangle()
                            .fill(Color(.separator))
                            .frame(height: 1)
                    }
                    .padding(.vertical, 4)

                    // Email
                    Button {
                        authVM.showEmailSheet = true
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "envelope.fill")
                                .font(.title3)
                            Text("Continue with Email")
                                .font(.body.weight(.semibold))
                        }
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(Color.ctaBlue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }

                    // Guest
                    Button {
                        authVM.continueAsGuest()
                    } label: {
                        Text("Continue as Guest")
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 4)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
            }

            // Loading overlay
            if authVM.isLoading {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                ProgressView()
                    .scaleEffect(1.5)
                    .tint(.white)
            }
        }
        .alert("Error", isPresented: Binding(
            get: { authVM.errorMessage != nil },
            set: { if !$0 { authVM.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(authVM.errorMessage ?? "")
        }
        .sheet(isPresented: $authVM.showEmailSheet) {
            EmailAuthView()
                .environmentObject(authVM)
                .presentationDetents([.medium, .large])
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(Color.chooseuBlue)
                .frame(width: 30)
            Text(text)
                .font(.body)
        }
    }
}
