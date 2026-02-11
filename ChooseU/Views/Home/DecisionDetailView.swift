import SwiftUI

struct DecisionDetailView: View {
    let decision: Decision
    @State private var showWhatIf = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    if let category = decision.category, !category.isEmpty {
                        Text(category.uppercased())
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.accentColor)
                    }

                    if let results = decision.results {
                        VStack(spacing: 4) {
                            Image(systemName: "trophy.fill")
                                .font(.title)
                                .foregroundColor(.yellow)
                            Text(decision.optionName(for: results.winnerId))
                                .font(.title2)
                                .fontWeight(.bold)
                            Text("Winner")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }

                // Radar Chart
                if decision.criteria.count >= 3 {
                    VStack(alignment: .leading) {
                        Text("Comparison")
                            .font(.headline)
                        RadarChartView(decision: decision)
                            .frame(height: 250)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(14)
                }

                // Score breakdown
                if let results = decision.results {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Rankings")
                            .font(.headline)

                        ForEach(results.rankedOptions, id: \.optionId) { ranked in
                            HStack {
                                Text("#\(Int(ranked.rank))")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundColor(.secondary)
                                    .frame(width: 30)

                                Text(decision.optionName(for: ranked.optionId))
                                    .font(.body)

                                Spacer()

                                Text(String(format: "%.2f", ranked.totalScore))
                                    .font(.body)
                                    .fontWeight(.semibold)
                            }
                            .padding(.vertical, 6)

                            if ranked.optionId != results.rankedOptions.last?.optionId {
                                Divider()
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
                        }
                        .padding()
                        .background(Color.purple.opacity(0.06))
                        .cornerRadius(14)
                    }
                }

                // Criteria weights
                VStack(alignment: .leading, spacing: 8) {
                    Text("Criteria & Weights")
                        .font(.headline)

                    ForEach(decision.criteria, id: \.id) { criterion in
                        HStack {
                            Text(criterion.name)
                            if criterion.isAISuggested {
                                Image(systemName: "sparkles")
                                    .font(.caption2)
                                    .foregroundColor(.purple)
                            }
                            Spacer()
                            HStack(spacing: 2) {
                                ForEach(0..<5) { i in
                                    Circle()
                                        .fill(i < Int(criterion.weight) ? Color.accentColor : Color(.systemGray5))
                                        .frame(width: 8, height: 8)
                                }
                            }
                        }
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(14)

                // Date
                Text(decision.formattedDate)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
        }
        .navigationTitle(decision.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
