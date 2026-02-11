import SwiftUI

struct Step2_CriteriaView: View {
    @ObservedObject var vm: DecisionFlowViewModel
    @State private var newCriterionName = ""

    private let presets = ["Cost", "Quality", "Time", "Fun", "Convenience", "Health", "Safety", "Growth"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("What matters to you?")
                    .font(.headline)

                // AI Suggested Criteria
                if !vm.aiSuggestedCriteria.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("AI Suggestions", systemImage: "sparkles")
                            .font(.subheadline)
                            .foregroundColor(.purple)

                        FlowLayoutView(items: vm.aiSuggestedCriteria) { name in
                            Button {
                                vm.addCriterion(name: name, isAISuggested: true)
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: "sparkles")
                                        .font(.caption2)
                                    Text(name)
                                        .font(.caption)
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color.purple.opacity(0.1))
                                .foregroundColor(.purple)
                                .cornerRadius(20)
                            }
                            .disabled(vm.criteria.contains { $0.name.lowercased() == name.lowercased() })
                        }
                    }
                }

                // Common Presets
                VStack(alignment: .leading, spacing: 8) {
                    Text("Common Criteria")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    FlowLayoutView(items: presets) { name in
                        let isAdded = vm.criteria.contains { $0.name.lowercased() == name.lowercased() }
                        Button {
                            vm.addCriterion(name: name, isAISuggested: false)
                        } label: {
                            Text(name)
                                .font(.caption)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(isAdded ? Color.accentColor.opacity(0.2) : Color(.systemGray6))
                                .foregroundColor(isAdded ? .accentColor : .primary)
                                .cornerRadius(20)
                        }
                        .disabled(isAdded)
                    }
                }

                // Custom Entry
                HStack(spacing: 8) {
                    TextField("Custom criterion...", text: $newCriterionName)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit {
                            if !newCriterionName.isEmpty {
                                vm.addCriterion(name: newCriterionName, isAISuggested: false)
                                newCriterionName = ""
                            }
                        }

                    Button {
                        vm.addCriterion(name: newCriterionName, isAISuggested: false)
                        newCriterionName = ""
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                    .disabled(newCriterionName.trimmingCharacters(in: .whitespaces).isEmpty)
                }

                Divider()

                // Selected Criteria
                VStack(alignment: .leading, spacing: 8) {
                    Text("Selected (\(vm.criteria.count))")
                        .font(.subheadline)
                        .fontWeight(.semibold)

                    if vm.criteria.isEmpty {
                        Text("Select or add at least one criterion")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }

                    ForEach(vm.criteria) { criterion in
                        HStack {
                            Text(criterion.name)
                                .font(.body)

                            if criterion.isAISuggested {
                                Image(systemName: "sparkles")
                                    .font(.caption)
                                    .foregroundColor(.purple)
                            }

                            Spacer()

                            Button {
                                withAnimation { vm.removeCriterion(criterion.id) }
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                    }
                }
            }
            .padding()
        }
        .onAppear {
            vm.fetchAISuggestedCriteria()
        }
    }
}

/// Simple flow layout that wraps items to the next line
struct FlowLayoutView<Item: Hashable, Content: View>: View {
    let items: [Item]
    let content: (Item) -> Content

    var body: some View {
        // Simplified: uses horizontal scroll for now
        // Replace with a true flow layout for production
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(items, id: \.self) { item in
                    content(item)
                }
            }
        }
    }
}
