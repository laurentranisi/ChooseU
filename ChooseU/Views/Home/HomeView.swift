import SwiftUI

struct HomeView: View {
    @StateObject private var vm = HomeViewModel()
    @State private var showDecisionFlow = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.white.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // ChooseU Logo
                        HStack(spacing: 0) {
                            Text("Choose")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(.black)
                            Text("U")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(.chooseuBlue)
                        }
                        .padding(.top, 8)

                        // Greeting
                        Text("Hello, Lauren! What will you decide today?")
                            .font(.system(size: 28))
                            .foregroundColor(.black)
                            .fixedSize(horizontal: false, vertical: true)

                        // Start New Decision CTA
                        Button {
                            showDecisionFlow = true
                        } label: {
                            Text("Start new decision")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 28)
                                .background(Color.ctaBlue)
                                .cornerRadius(28)
                        }

                        // Recent Decisions
                        if vm.recentDecisions.isEmpty {
                            emptyStateCard
                        } else {
                            recentDecisionsList
                        }
                    }
                    .padding(.horizontal, 22)
                    .padding(.bottom, 100)
                }

                // Floating Action Button
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button {
                            showDecisionFlow = true
                        } label: {
                            Image(systemName: "plus")
                                .font(.system(size: 24, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 64, height: 64)
                                .background(Color.chooseuBlue)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
                        }
                        .padding(.trailing, 24)
                        .padding(.bottom, 16)
                    }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Decision.self) { decision in
                DecisionDetailView(decision: decision)
            }
            .fullScreenCover(isPresented: $showDecisionFlow) {
                DecisionFlowSheet()
            }
        }
    }

    // MARK: - Empty State

    private var emptyStateCard: some View {
        ZStack {
            Image("nature_background")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 22))
                .opacity(0.2)

            Text("Recent decisions will appear here")
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.textGray)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 200)
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }

    // MARK: - Recent Decisions List

    private var recentDecisionsList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Decisions")
                .font(.headline)
                .foregroundColor(.black)

            ForEach(vm.recentDecisions) { decision in
                NavigationLink(value: decision) {
                    DecisionPreviewCard(decision: decision)
                }
                .buttonStyle(.plain)
            }
        }
    }
}
