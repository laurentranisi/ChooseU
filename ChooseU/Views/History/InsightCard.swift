import SwiftUI

struct InsightCard: View {
    let insight: AIInsight

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: insight.icon)
                .font(.title3)
                .foregroundStyle(.purple)

            Text(insight.content)
                .font(.subheadline)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .frame(width: 200, alignment: .topLeading)
        .background(Color.purple.opacity(0.08))
        .cornerRadius(14)
    }
}
