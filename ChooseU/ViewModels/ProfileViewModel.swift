import Foundation
import Combine

@MainActor
class ProfileViewModel: ObservableObject {
    @Published var profile: UserProfile?
    @Published var defaultCriteria: [String] = []
    @Published var aiEnabled = true
    @Published var learningLevel = "moderate"
    @Published var isLoading = true
    private var cancellables = Set<AnyCancellable>()

    let commonCriteria = [
        "Cost", "Quality", "Time", "Fun", "Convenience",
        "Health", "Safety", "Growth", "Distance", "Value"
    ]

    init() {
        loadProfile()
    }

    func loadProfile() {
        // TODO: Replace with Convex subscription
        // convex.subscribe(to: "users:getProfile", yielding: UserProfile?.self)
        isLoading = false
    }

    func addDefaultCriterion(_ name: String) {
        guard !defaultCriteria.contains(name) else { return }
        defaultCriteria.append(name)
        saveDefaultCriteria()
    }

    func removeDefaultCriterion(_ name: String) {
        defaultCriteria.removeAll { $0 == name }
        saveDefaultCriteria()
    }

    func saveDefaultCriteria() {
        // TODO: Call convex.mutation("users:updateDefaultCriteria", with: ["criteria": defaultCriteria])
    }

    func updateAIPersonalization() {
        // TODO: Call convex.mutation("users:updateAIPersonalization", with: [...])
    }
}
