import Foundation

struct AIPersonalizationSettings: Codable, Hashable {
    var enabled: Bool
    var learningLevel: String // "minimal" | "moderate" | "full"
}

struct UserProfile: Codable, Identifiable {
    let _id: String
    let userId: String
    var displayName: String?
    let isGuest: Bool
    var defaultCriteria: [String]?
    var aiPersonalization: AIPersonalizationSettings?
    let createdAt: Double

    var id: String { _id }
}
