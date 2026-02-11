import SwiftUI

struct HistoryView: View {
    @StateObject private var vm = HistoryViewModel()

    var body: some View {
        NavigationStack {
            List {
                // AI Insights
                if !vm.insights.isEmpty {
                    Section {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(vm.insights) { insight in
                                    InsightCard(insight: insight)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    } header: {
                        Label("AI Insights", systemImage: "sparkles")
                    }
                }

                // Category Filters
                if !vm.availableCategories.isEmpty {
                    Section {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                FilterChip(
                                    label: "All",
                                    isSelected: vm.selectedCategory == nil
                                ) {
                                    vm.selectedCategory = nil
                                }

                                ForEach(vm.availableCategories, id: \.self) { cat in
                                    FilterChip(
                                        label: cat,
                                        isSelected: vm.selectedCategory == cat
                                    ) {
                                        vm.selectedCategory = cat
                                    }
                                }
                            }
                        }
                    }
                }

                // Decisions List
                if vm.filteredDecisions.isEmpty {
                    Section {
                        VStack(spacing: 12) {
                            Image(systemName: "magnifyingglass")
                                .font(.title)
                                .foregroundColor(.secondary)
                            Text("No decisions found")
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                    }
                } else {
                    Section("Decisions (\(vm.filteredDecisions.count))") {
                        ForEach(vm.filteredDecisions) { decision in
                            NavigationLink(value: decision) {
                                DecisionPreviewCard(decision: decision)
                            }
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                        }
                    }
                }
            }
            .searchable(text: $vm.searchText, prompt: "Search decisions...")
            .navigationTitle("History")
            .navigationDestination(for: Decision.self) { decision in
                DecisionDetailView(decision: decision)
            }
        }
    }
}

struct FilterChip: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.caption)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.accentColor : Color(.systemGray6))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(20)
        }
    }
}
