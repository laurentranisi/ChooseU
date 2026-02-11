import SwiftUI

struct Step3_WeightsView: View {
    @ObservedObject var vm: DecisionFlowViewModel

    private let importanceLabels = ["", "Low", "Medium-Low", "Medium", "Medium-High", "High"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("How important is each criterion?")
                        .font(.headline)
                    Text("Drag sliders to assign importance (1 = low, 5 = high)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                // AI suggested weights hint
                if let suggestedWeights = vm.aiSuggestedWeights {
                    HStack {
                        Image(systemName: "sparkles")
                            .foregroundColor(.purple)
                        Text("AI suggested weights available")
                            .font(.caption)
                            .foregroundColor(.purple)
                        Spacer()
                        Button("Apply") {
                            for i in vm.criteria.indices {
                                if let suggested = suggestedWeights[vm.criteria[i].name] {
                                    vm.criteria[i].weight = suggested
                                }
                            }
                        }
                        .font(.caption)
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                    .padding()
                    .background(Color.purple.opacity(0.08))
                    .cornerRadius(12)
                }

                ForEach($vm.criteria) { $criterion in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(criterion.name)
                                .font(.body)
                                .fontWeight(.medium)
                            Spacer()
                            Text(importanceLabels[Int(criterion.weight)])
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .frame(width: 90, alignment: .trailing)
                            Text(String(format: "%.0f", criterion.weight))
                                .font(.headline)
                                .foregroundColor(.accentColor)
                                .frame(width: 24)
                        }

                        Slider(value: $criterion.weight, in: 1...5, step: 1)
                            .tint(.accentColor)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
            }
            .padding()
        }
        .onAppear {
            vm.fetchAISuggestedWeights()
        }
    }
}
