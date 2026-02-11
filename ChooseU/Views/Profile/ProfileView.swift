import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var vm = ProfileViewModel()

    var body: some View {
        NavigationStack {
            List {
                // Account
                Section("Account") {
                    if authVM.authState == .guest {
                        HStack {
                            Image(systemName: "person.crop.circle.badge.questionmark")
                                .font(.title2)
                                .foregroundColor(.secondary)
                            VStack(alignment: .leading) {
                                Text("Guest User")
                                    .font(.headline)
                                Text("Sign in to save your decisions")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    } else {
                        HStack {
                            Image(systemName: "person.crop.circle.fill")
                                .font(.title2)
                                .foregroundColor(.accentColor)
                            Text(authVM.userName ?? "User")
                                .font(.headline)
                        }
                    }
                }

                // Default Criteria
                Section {
                    ForEach(vm.defaultCriteria, id: \.self) { criterion in
                        HStack {
                            Text(criterion)
                            Spacer()
                            Button {
                                vm.removeDefaultCriterion(criterion)
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundColor(.red)
                            }
                        }
                    }

                    // Quick-add common criteria
                    let available = vm.commonCriteria.filter { !vm.defaultCriteria.contains($0) }
                    if !available.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(available, id: \.self) { criterion in
                                    Button {
                                        vm.addDefaultCriterion(criterion)
                                    } label: {
                                        Label(criterion, systemImage: "plus")
                                            .font(.caption)
                                    }
                                    .buttonStyle(.bordered)
                                    .controlSize(.small)
                                }
                            }
                        }
                    }
                } header: {
                    Text("Default Criteria")
                } footer: {
                    Text("These criteria will be pre-selected when you start a new decision.")
                }

                // AI Personalization
                Section {
                    Toggle("AI Suggestions", isOn: $vm.aiEnabled)
                        .onChange(of: vm.aiEnabled) {
                            vm.updateAIPersonalization()
                        }

                    if vm.aiEnabled {
                        Picker("Learning Level", selection: $vm.learningLevel) {
                            Text("Minimal").tag("minimal")
                            Text("Moderate").tag("moderate")
                            Text("Full").tag("full")
                        }
                        .onChange(of: vm.learningLevel) {
                            vm.updateAIPersonalization()
                        }
                    }
                } header: {
                    Label("AI Personalization", systemImage: "sparkles")
                } footer: {
                    Text("Controls how much AI learns from your past decisions to personalize suggestions.")
                }

                // Sign Out
                Section {
                    Button(role: .destructive) {
                        authVM.signOut()
                    } label: {
                        HStack {
                            Spacer()
                            Text(authVM.authState == .guest ? "Exit Guest Mode" : "Sign Out")
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Profile")
        }
    }
}
