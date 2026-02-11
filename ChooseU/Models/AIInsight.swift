import Foundation

struct AIInsight: Codable, Identifiable {
    let _id: String
    let userId: String
    let insightType: String // "preference_pattern" | "criteria_tendency" | "category_trend"
    let content: String
    let generatedAt: Double

    var id: String { _id }

    var icon: String {
        switch insightType {
        case "preference_pattern": return "heart.fill"
        case "criteria_tendency": return "slider.horizontal.3"
        case "category_trend": return "chart.line.uptrend.xyaxis"
        default: return "sparkles"
        }
    }
}
