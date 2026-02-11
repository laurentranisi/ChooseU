import SwiftUI

struct HomeView: View {
    @StateObject private var vm = HomeViewModel()
    @State private var showDecisionFlow = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // New Decision CTA
                    Button {
                        showDecisionFlow = true
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                            Text("Start New Decision")
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(16)
                    }
                    .padding(.horizontal)

                    // Recent Decisions
                    if vm.recentDecisions.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "tray")
                                .font(.system(size: 48))
                                .foregroundColor(.secondary.opacity(0.5))
                            Text("No decisions yet")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            Text("Start your first decision to see it here.")
                                .font(.subheadline)
                                .foregroundColor(.secondary.opacity(0.8))
                        }
                        .padding(.top, 60)
                    } else {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Recent Decisions")
                                .font(.headline)
                                .padding(.horizontal)

                            ForEach(vm.recentDecisions) { decision in
                                NavigationLink(value: decision) {
                                    DecisionPreviewCard(decision: decision)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.top)
            }
            .navigationTitle("ChooseU")
            .navigationDestination(for: Decision.self) { decision in
                DecisionDetailView(decision: decision)
            }
            .fullScreenCover(isPresented: $showDecisionFlow) {
                DecisionFlowSheet()
            }
        }
    }
}
