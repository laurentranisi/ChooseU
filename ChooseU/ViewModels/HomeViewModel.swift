import Foundation
import Combine

@MainActor
class HomeViewModel: ObservableObject {
    @Published var recentDecisions: [Decision] = []
    @Published var isLoading = true
    private var cancellables = Set<AnyCancellable>()

    init() {
        loadRecentDecisions()
    }

    func loadRecentDecisions() {
        // TODO: Replace with Convex subscription
        // convex.subscribe(to: "decisions:getRecent", yielding: [Decision].self, with: ["limit": 5])
        //     .replaceError(with: [])
        //     .receive(on: DispatchQueue.main)
        //     .assign(to: &$recentDecisions)
        isLoading = false
    }
}
