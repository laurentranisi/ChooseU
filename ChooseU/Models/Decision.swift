import Foundation

struct DecisionOption: Codable, Identifiable, Hashable {
    let id: String
    var name: String
    var notes: String?

    init(id: String = UUID().uuidString, name: String, notes: String? = nil) {
        self.id = id
        self.name = name
        self.notes = notes
    }
}

struct DecisionCriterion: Codable, Identifiable, Hashable {
    let id: String
    var name: String
    var weight: Double
    var isAISuggested: Bool

    init(id: String = UUID().uuidString, name: String, weight: Double = 3.0, isAISuggested: Bool = false) {
        self.id = id
        self.name = name
        self.weight = weight
        self.isAISuggested = isAISuggested
    }
}

struct DecisionScore: Codable, Hashable {
    let optionId: String
    let criterionId: String
    var value: Double
}

struct RankedOption: Codable, Hashable {
    let optionId: String
    let totalScore: Double
    let rank: Double
}

struct DecisionResults: Codable, Hashable {
    let rankedOptions: [RankedOption]
    let winnerId: String
    var aiExplanation: String?
    var aiConfidence: Double?
}

struct Decision: Codable, Identifiable, Hashable {
    let _id: String
    let userId: String
    let title: String
    let category: String?
    let status: String
    let options: [DecisionOption]
    let criteria: [DecisionCriterion]
    let scores: [DecisionScore]
    let results: DecisionResults?
    let createdAt: Double
    let completedAt: Double?

    var id: String { _id }

    var formattedDate: String {
        let date = Date(timeIntervalSince1970: createdAt / 1000)
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: date, relativeTo: Date())
    }

    func optionName(for optionId: String) -> String {
        options.first(where: { $0.id == optionId })?.name ?? "Unknown"
    }

    static func == (lhs: Decision, rhs: Decision) -> Bool {
        lhs._id == rhs._id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(_id)
    }
}
