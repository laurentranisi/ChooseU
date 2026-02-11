import SwiftUI

struct RadarChartView: View {
    let decision: Decision
    let maxScore: Double = 10.0

    private var criteriaLabels: [String] {
        decision.criteria.map(\.name)
    }

    private var optionData: [(name: String, scores: [Double])] {
        decision.options.map { option in
            let scores = decision.criteria.map { criterion in
                decision.scores
                    .first(where: { $0.optionId == option.id && $0.criterionId == criterion.id })?
                    .value ?? 0
            }
            return (name: option.name, scores: scores)
        }
    }

    private let optionColors: [Color] = [.blue, .green, .orange, .purple, .red]

    var body: some View {
        VStack {
            GeometryReader { geo in
                let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
                let radius = min(geo.size.width, geo.size.height) / 2 - 30

                ZStack {
                    // Grid circles
                    ForEach(1...5, id: \.self) { ring in
                        let r = radius * Double(ring) / 5.0
                        radarPath(sides: criteriaLabels.count, radius: r, center: center)
                            .stroke(Color(.systemGray4), lineWidth: 0.5)
                    }

                    // Axis lines
                    ForEach(0..<criteriaLabels.count, id: \.self) { i in
                        let angle = angleFor(index: i, total: criteriaLabels.count)
                        let end = pointOnCircle(center: center, radius: radius, angle: angle)
                        Path { path in
                            path.move(to: center)
                            path.addLine(to: end)
                        }
                        .stroke(Color(.systemGray4), lineWidth: 0.5)

                        // Labels
                        let labelPoint = pointOnCircle(center: center, radius: radius + 18, angle: angle)
                        Text(criteriaLabels[i])
                            .font(.caption2)
                            .position(labelPoint)
                    }

                    // Option polygons
                    ForEach(optionData.indices, id: \.self) { i in
                        let data = optionData[i]
                        let color = optionColors[i % optionColors.count]

                        dataPath(scores: data.scores, radius: radius, center: center)
                            .fill(color.opacity(0.15))

                        dataPath(scores: data.scores, radius: radius, center: center)
                            .stroke(color, lineWidth: 2)
                    }
                }
            }

            // Legend
            HStack(spacing: 16) {
                ForEach(optionData.indices, id: \.self) { i in
                    HStack(spacing: 4) {
                        Circle()
                            .fill(optionColors[i % optionColors.count])
                            .frame(width: 8, height: 8)
                        Text(optionData[i].name)
                            .font(.caption2)
                    }
                }
            }
        }
    }

    private func angleFor(index: Int, total: Int) -> Double {
        let slice = 2 * .pi / Double(total)
        return slice * Double(index) - .pi / 2
    }

    private func pointOnCircle(center: CGPoint, radius: Double, angle: Double) -> CGPoint {
        CGPoint(
            x: center.x + radius * cos(angle),
            y: center.y + radius * sin(angle)
        )
    }

    private func radarPath(sides: Int, radius: Double, center: CGPoint) -> Path {
        Path { path in
            for i in 0..<sides {
                let angle = angleFor(index: i, total: sides)
                let point = pointOnCircle(center: center, radius: radius, angle: angle)
                if i == 0 { path.move(to: point) }
                else { path.addLine(to: point) }
            }
            path.closeSubpath()
        }
    }

    private func dataPath(scores: [Double], radius: Double, center: CGPoint) -> Path {
        Path { path in
            for i in 0..<scores.count {
                let angle = angleFor(index: i, total: scores.count)
                let r = radius * scores[i] / maxScore
                let point = pointOnCircle(center: center, radius: r, angle: angle)
                if i == 0 { path.move(to: point) }
                else { path.addLine(to: point) }
            }
            path.closeSubpath()
        }
    }
}
