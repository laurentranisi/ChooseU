import SwiftUI

struct DecisionPreviewCard: View {
    let decision: Decision

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Title & Category
            HStack {
                Text(decision.title)
                    .font(.headline)
                    .lineLimit(1)

                Spacer()

                if let category = decision.category, !category.isEmpty {
                    Text(category)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.blue.opacity(0.1))
                        .foregroundColor(.blue)
                        .cornerRadius(6)
                }
            }

            // Winner
            if let results = decision.results {
                HStack(spacing: 6) {
                    Image(systemName: "trophy.fill")
                        .foregroundColor(.yellow)
                        .font(.caption)

                    Text(decision.optionName(for: results.winnerId))
                        .font(.subheadline)
                        .fontWeight(.semibold)

                    Spacer()

                    Text(String(format: "%.1f", results.rankedOptions.first?.totalScore ?? 0))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }

            // Options summary
            HStack(spacing: 4) {
                ForEach(decision.options.prefix(4)) { option in
                    Text(option.name)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color(.systemGray6))
                        .cornerRadius(4)
                }
                if decision.options.count > 4 {
                    Text("+\(decision.options.count - 4)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }

            // Date
            Text(decision.formattedDate)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
        .padding(.horizontal)
    }
}
