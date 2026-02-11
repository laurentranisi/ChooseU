import SwiftUI

struct BarChartView: View {
    let items: [(label: String, value: Double)]

    var maxValue: Double {
        items.map(\.value).max() ?? 1.0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(items.indices, id: \.self) { index in
                let item = items[index]
                let isFirst = index == 0

                HStack(spacing: 8) {
                    Text(item.label)
                        .font(.caption)
                        .frame(width: 80, alignment: .trailing)
                        .lineLimit(1)

                    GeometryReader { geo in
                        RoundedRectangle(cornerRadius: 4)
                            .fill(barColor(index: index))
                            .frame(width: max(4, geo.size.width * item.value / max(maxValue, 0.01)))
                    }
                    .frame(height: 20)

                    Text(String(format: "%.2f", item.value))
                        .font(.caption)
                        .fontWeight(isFirst ? .bold : .regular)
                        .frame(width: 40, alignment: .leading)
                }
            }
        }
    }

    private func barColor(index: Int) -> Color {
        switch index {
        case 0: return .green
        case 1: return .blue
        case 2: return .orange
        default: return .gray
        }
    }
}
