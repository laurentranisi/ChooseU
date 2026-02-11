import Foundation
import Combine

@MainActor
class HistoryViewModel: ObservableObject {
    @Published var allDecisions: [Decision] = []
    @Published var searchText = ""
    @Published var selectedCategory: String? = nil
    @Published var insights: [AIInsight] = []
    @Published var isLoading = true
    private var cancellables = Set<AnyCancellable>()

    var filteredDecisions: [Decision] {
        var result = allDecisions
        if !searchText.isEmpty {
            result = result.filter {
                $0.title.localizedCaseInsensitiveContains(searchText)
            }
        }
        if let cat = selectedCategory {
            result = result.filter { $0.category == cat }
        }
        return result
    }

    var availableCategories: [String] {
        Array(Set(allDecisions.compactMap { $0.category })).sorted()
    }

    init() {
        loadDecisions()
        loadInsights()
    }

    func loadDecisions() {
        // TODO: Replace with Convex subscription
        // convex.subscribe(to: "decisions:getAll", yielding: [Decision].self)
        //     .replaceError(with: [])
        //     .receive(on: DispatchQueue.main)
        //     .assign(to: &$allDecisions)
        isLoading = false
    }

    func loadInsights() {
        // TODO: Replace with Convex subscription
        // convex.subscribe(to: "insights:getForUser", yielding: [AIInsight].self)
        //     .replaceError(with: [])
        //     .receive(on: DispatchQueue.main)
        //     .assign(to: &$insights)
    }
}
