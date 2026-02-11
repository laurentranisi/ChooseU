import SwiftUI

struct EmailAuthView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Mode toggle
                Picker("Mode", selection: $authVM.isSignUpMode) {
                    Text("Sign In").tag(false)
                    Text("Sign Up").tag(true)
                }
                .pickerStyle(.segmented)
                .padding(.top)

                VStack(spacing: 16) {
                    // Name field (sign-up only)
                    if authVM.isSignUpMode {
                        TextField("Full Name", text: $authVM.nameInput)
                            .textContentType(.name)
                            .autocorrectionDisabled()
                            .padding()
                            .background(Color(.secondarySystemBackground))
                            .cornerRadius(12)
                    }

                    // Email field
                    TextField("Email", text: $authVM.emailInput)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(12)

                    // Password field
                    SecureField("Password", text: $authVM.passwordInput)
                        .textContentType(authVM.isSignUpMode ? .newPassword : .password)
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(12)
                }

                // Submit button
                Button {
                    authVM.signInWithEmail()
                } label: {
                    Group {
                        if authVM.isLoading {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text(authVM.isSignUpMode ? "Create Account" : "Sign In")
                                .font(.body.weight(.semibold))
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(Color.ctaBlue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .disabled(authVM.isLoading)

                Spacer()
            }
            .padding(.horizontal, 24)
            .navigationTitle(authVM.isSignUpMode ? "Create Account" : "Sign In")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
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
        }
    }
}
