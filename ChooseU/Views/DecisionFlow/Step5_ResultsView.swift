import SwiftUI

struct Step5_ResultsView: View {
    @ObservedObject var vm: DecisionFlowViewModel
    @State private var showWhatIf = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                if let results = vm.results {
                    // Winner announcement
                    VStack(spacing: 12) {
                        Image(systemName: "trophy.fill")
                            .font(.system(size: 48))
                            .foregroundColor(.yellow)

                        Text(vm.options.first(where: { $0.id == results.winnerId })?.name ?? "")
                            .font(.title)
                            .fontWeight(.bold)

                        Text("Recommended Choice")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 16)

                    // Score bars
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Scores")
                            .font(.headline)

                        ForEach(results.rankedOptions, id: \.optionId) { ranked in
                            let optionName = vm.options.first(where: { $0.id == ranked.optionId })?.name ?? ""
                            let isWinner = ranked.optionId == results.winnerId
                            let maxScore = results.rankedOptions.first?.totalScore ?? 1

                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    if isWinner {
                                        Image(systemName: "trophy.fill")
                                            .font(.caption)
                                            .foregroundColor(.yellow)
                                    }
                                    Text(optionName)
                                        .font(.subheadline)
                                        .fontWeight(isWinner ? .bold : .regular)
                                    Spacer()
                                    Text(String(format: "%.2f", ranked.totalScore))
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                }

                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(Color(.systemGray5))
                                            .frame(height: 12)

                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(isWinner ? Color.green : Color.accentColor.opacity(0.7))
                                            .frame(
                                                width: max(0, geo.size.width * ranked.totalScore / max(maxScore, 1)),
                                                height: 12
                                            )
                                    }
                                }
                                .frame(height: 12)
                            }
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(14)

                    // AI Explanation
                    if let explanation = results.aiExplanation {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("AI Analysis", systemImage: "sparkles")
                                .font(.headline)
                                .foregroundColor(.purple)

                            Text(explanation)
                                .font(.body)
                                .foregroundColor(.secondary)
                        }
                        .padding()
                        .background(Color.purple.opacity(0.06))
                        .cornerRadius(14)
                    }

                    // Detailed breakdown
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Breakdown by Criterion")
                            .font(.headline)

                        ForEach(vm.criteria) { criterion in
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(criterion.name)
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                    Spacer()
                                    Text("Weight: \(Int(criterion.weight))")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                                HStack(spacing: 8) {
                                    ForEach(vm.options) { option in
                                        let score = vm.getScore(optionId: option.id, criterionId: criterion.id)
                                        VStack {
                                            Text(String(format: "%.0f", score))
                                                .font(.caption2)
                                                .fontWeight(.bold)
                                            Text(option.name)
                                                .font(.caption2)
                                                .lineLimit(1)
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 4)
                                        .background(Color(.systemGray6))
                                        .cornerRadius(6)
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(14)

                    // What-If button
                    Button {
                        showWhatIf = true
                    } label: {
                        Label("What-If Analysis", systemImage: "slider.horizontal.3")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.orange.opacity(0.15))
                            .foregroundColor(.orange)
                            .cornerRadius(12)
                    }
                }
            }
            .padding()
        }
        .sheet(isPresented: $showWhatIf) {
            WhatIfView(vm: vm)
        }
    }
}
