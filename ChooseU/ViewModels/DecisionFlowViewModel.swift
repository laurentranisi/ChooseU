import Foundation
import Combine

@MainActor
class DecisionFlowViewModel: ObservableObject {

    // MARK: - Step Definition

    enum Step: Int, CaseIterable {
        case options = 0
        case criteria
        case weights
        case scoring
        case results

        var title: String {
            switch self {
            case .options: return "Options"
            case .criteria: return "Criteria"
            case .weights: return "Weights"
            case .scoring: return "Scoring"
            case .results: return "Results"
            }
        }
    }

    // MARK: - State

    @Published var currentStep: Step = .options
    @Published var title: String = ""
    @Published var category: String = ""
    @Published var options: [DecisionOption] = []
    @Published var criteria: [DecisionCriterion] = []
    @Published var scores: [String: [String: Double]] = [:] // [optionId: [criterionId: value]]
    @Published var results: DecisionResults?
    @Published var isLoading = false
    @Published var aiSuggestedCriteria: [String] = []
    @Published var aiSuggestedWeights: [String: Double]? = nil

    // MARK: - Validation

    var canAdvance: Bool {
        switch currentStep {
        case .options: return options.count >= 2 && !title.trimmingCharacters(in: .whitespaces).isEmpty
        case .criteria: return !criteria.isEmpty
        case .weights: return true
        case .scoring: return allScoresCompleted
        case .results: return true
        }
    }

    private var allScoresCompleted: Bool {
        for option in options {
            for criterion in criteria {
                guard scores[option.id]?[criterion.id] != nil else { return false }
            }
        }
        return true
    }

    // MARK: - Navigation

    func advance() {
        guard canAdvance else { return }
        guard let next = Step(rawValue: currentStep.rawValue + 1) else { return }

        if next == .results {
            calculateResults()
        }
        currentStep = next
    }

    func goBack() {
        guard let prev = Step(rawValue: currentStep.rawValue - 1) else { return }
        currentStep = prev
    }

    // MARK: - Option Management

    func addOption(name: String) {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        options.append(DecisionOption(name: name))
    }

    func removeOption(_ id: String) {
        options.removeAll { $0.id == id }
        scores.removeValue(forKey: id)
    }

    // MARK: - Criteria Management

    func addCriterion(name: String, isAISuggested: Bool) {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        guard !criteria.contains(where: { $0.name.lowercased() == name.lowercased() }) else { return }
        criteria.append(DecisionCriterion(name: name, isAISuggested: isAISuggested))
    }

    func removeCriterion(_ id: String) {
        criteria.removeAll { $0.id == id }
        for optionId in scores.keys {
            scores[optionId]?.removeValue(forKey: id)
        }
    }

    // MARK: - Scoring

    func getScore(optionId: String, criterionId: String) -> Double {
        scores[optionId]?[criterionId] ?? 5.0
    }

    func setScore(optionId: String, criterionId: String, value: Double) {
        if scores[optionId] == nil {
            scores[optionId] = [:]
        }
        scores[optionId]?[criterionId] = value
    }

    // MARK: - Calculation

    func calculateResults() {
        // Initialize any missing scores to default
        for option in options {
            for criterion in criteria {
                if scores[option.id]?[criterion.id] == nil {
                    setScore(optionId: option.id, criterionId: criterion.id, value: 5.0)
                }
            }
        }

        let totalWeight = criteria.reduce(0.0) { $0 + $1.weight }
        guard totalWeight > 0 else { return }

        var ranked: [(optionId: String, score: Double)] = []
        for option in options {
            var total = 0.0
            for criterion in criteria {
                let normalizedWeight = criterion.weight / totalWeight
                let score = getScore(optionId: option.id, criterionId: criterion.id)
                total += score * normalizedWeight
            }
            ranked.append((option.id, total))
        }

        ranked.sort { $0.score > $1.score }

        let rankedOptions = ranked.enumerated().map { index, item in
            RankedOption(
                optionId: item.optionId,
                totalScore: item.score,
                rank: Double(index + 1)
            )
        }

        results = DecisionResults(
            rankedOptions: rankedOptions,
            winnerId: ranked.first?.optionId ?? ""
        )
    }

    /// Recalculate with custom weights (for What-If analysis)
    func recalculateWithWeights(_ customWeights: [String: Double]) -> DecisionResults? {
        let totalWeight = customWeights.values.reduce(0.0, +)
        guard totalWeight > 0 else { return nil }

        var ranked: [(optionId: String, score: Double)] = []
        for option in options {
            var total = 0.0
            for criterion in criteria {
                let weight = customWeights[criterion.id] ?? criterion.weight
                let normalizedWeight = weight / totalWeight
                let score = getScore(optionId: option.id, criterionId: criterion.id)
                total += score * normalizedWeight
            }
            ranked.append((option.id, total))
        }

        ranked.sort { $0.score > $1.score }

        let rankedOptions = ranked.enumerated().map { index, item in
            RankedOption(
                optionId: item.optionId,
                totalScore: item.score,
                rank: Double(index + 1)
            )
        }

        return DecisionResults(
            rankedOptions: rankedOptions,
            winnerId: ranked.first?.optionId ?? ""
        )
    }

    // MARK: - Persistence

    func saveDecision() async {
        guard let results else { return }
        isLoading = true

        let flatScores = scores.flatMap { (optionId, criterionScores) in
            criterionScores.map { (criterionId, value) in
                ["optionId": optionId, "criterionId": criterionId, "value": value] as [String: Any]
            }
        }

        // TODO: Call convex.mutation("decisions:create", with: [...])
        // For now, just mark as saved
        isLoading = false
    }

    // MARK: - AI Integration

    func fetchAISuggestedCriteria() {
        guard !title.isEmpty, options.count >= 2 else { return }
        isLoading = true

        Task {
            do {
                // TODO: Call convex.action("ai:suggestCriteria", with: [...])
                // For now, provide defaults based on common decision types
                aiSuggestedCriteria = suggestDefaultCriteria()
            }
            isLoading = false
        }
    }

    func fetchAISuggestedWeights() {
        guard !criteria.isEmpty else { return }

        Task {
            // TODO: Call convex.action("ai:suggestWeights", with: [...])
        }
    }

    private func suggestDefaultCriteria() -> [String] {
        let lowercaseTitle = title.lowercased()
        if lowercaseTitle.contains("eat") || lowercaseTitle.contains("food") || lowercaseTitle.contains("restaurant") {
            return ["Taste", "Price", "Distance", "Atmosphere", "Health"]
        } else if lowercaseTitle.contains("job") || lowercaseTitle.contains("career") {
            return ["Salary", "Growth", "Work-Life Balance", "Culture", "Location"]
        } else if lowercaseTitle.contains("travel") || lowercaseTitle.contains("trip") {
            return ["Cost", "Weather", "Activities", "Safety", "Culture"]
        } else {
            return ["Cost", "Quality", "Convenience", "Enjoyment", "Long-term Value"]
        }
    }
}
