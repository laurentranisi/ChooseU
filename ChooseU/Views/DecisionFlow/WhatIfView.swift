import SwiftUI

struct WhatIfView: View {
    @ObservedObject var vm: DecisionFlowViewModel
    @Environment(\.dismiss) var dismiss
    @State private var whatIfWeights: [String: Double] = [:]
    @State private var whatIfResults: DecisionResults?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    Text("Adjust weights to see how the results change")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)

                    // Weight sliders
                    ForEach(vm.criteria) { criterion in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(criterion.name)
                                    .font(.body)

                                Spacer()

                                let original = criterion.weight
                                let current = whatIfWeights[criterion.id] ?? original
                                if current != original {
                                    Text("\(Int(original)) -> \(Int(current))")
                                        .font(.caption)
                                        .foregroundColor(.orange)
                                } else {
                                    Text("\(Int(current))")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }

                            Slider(
                                value: Binding(
                                    get: { whatIfWeights[criterion.id] ?? criterion.weight },
                                    set: { newVal in
                                        whatIfWeights[criterion.id] = newVal
                                        recalculate()
                                    }
                                ),
                                in: 1...5,
                                step: 1
                            )
                            .tint(.orange)
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }

                    Divider()

                    // Updated results
                    if let results = whatIfResults ?? vm.results {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Updated Results")
                                    .font(.headline)

                                Spacer()

                                let originalWinner = vm.results?.winnerId
                                let newWinner = results.winnerId
                                if originalWinner != newWinner {
                                    Label("Winner changed!", systemImage: "exclamationmark.triangle.fill")
                                        .font(.caption)
                                        .foregroundColor(.orange)
                                }
                            }

                            ForEach(results.rankedOptions, id: \.optionId) { ranked in
                                let name = vm.options.first(where: { $0.id == ranked.optionId })?.name ?? ""
                                let isWinner = ranked.optionId == results.winnerId
                                let maxScore = results.rankedOptions.first?.totalScore ?? 1

                                HStack {
                                    if isWinner {
                                        Image(systemName: "trophy.fill")
                                            .foregroundColor(.yellow)
                                            .font(.caption)
                                    }
                                    Text(name)
                                        .fontWeight(isWinner ? .bold : .regular)
                                    Spacer()
                                    Text(String(format: "%.2f", ranked.totalScore))
                                        .fontWeight(.semibold)
                                }

                                GeometryReader { geo in
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(isWinner ? Color.green : Color.accentColor.opacity(0.6))
                                        .frame(width: geo.size.width * ranked.totalScore / max(maxScore, 1), height: 8)
                                }
                                .frame(height: 8)
                            }
                        }
                    }

                    // Reset button
                    Button("Reset to Original Weights") {
                        whatIfWeights.removeAll()
                        whatIfResults = nil
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
                .padding()
            }
            .navigationTitle("What-If Analysis")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .onAppear {
            for c in vm.criteria {
                whatIfWeights[c.id] = c.weight
            }
        }
    }

    private func recalculate() {
        whatIfResults = vm.recalculateWithWeights(whatIfWeights)
    }
}
