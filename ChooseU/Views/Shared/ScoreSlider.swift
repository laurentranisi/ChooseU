import SwiftUI

struct ScoreSlider: View {
    @Binding var value: Double

    var body: some View {
        HStack(spacing: 8) {
            Text("1")
                .font(.caption2)
                .foregroundColor(.secondary)

            Slider(value: $value, in: 1...10, step: 1)
                .tint(sliderColor)

            Text("10")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }

    private var sliderColor: Color {
        switch value {
        case 1...3: return .red
        case 4...6: return .orange
        case 7...8: return .blue
        case 9...10: return .green
        default: return .accentColor
        }
    }
}

struct WeightSlider: View {
    @Binding var value: Double
    let label: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(.body)
                Spacer()
                Text(String(format: "%.0f", value))
                    .font(.headline)
                    .foregroundColor(.accentColor)
            }

            HStack(spacing: 8) {
                Text("1")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Slider(value: $value, in: 1...5, step: 1)
                    .tint(.accentColor)
                Text("5")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
    }
}
