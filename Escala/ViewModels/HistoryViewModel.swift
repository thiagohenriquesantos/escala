
import Foundation

enum HistoryPeriod: String, CaseIterable, Identifiable {

    case allTime
    case last30Days
    case last90Days
    case thisYear

    var id: String {
        rawValue
    }

    var title: String {
        switch self {
        case .allTime:
            return "All Time"
        case .last30Days:
            return "Last 30 Days"
        case .last90Days:
            return "Last 90 Days"
        case .thisYear:
            return "This Year"
        }
    }
}

@MainActor
struct HistoryViewModel {

    func activities(
        from allActivities: [Activity],
        period: HistoryPeriod,
        now: Date = Date()
    ) -> [Activity] {

        StatisticsService.completedActivities(
            from: allActivities,
            period: period,
            now: now
        )
    }

    func filteredActivities(
        from activities: [Activity],
        searchText: String
    ) -> [Activity] {

        let query = searchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !query.isEmpty else {
            return activities
        }

        return activities.filter { activity in

            activity.title.localizedCaseInsensitiveContains(query) ||
            activity.activityDescription.localizedCaseInsensitiveContains(query) ||
            (activity.location?.localizedCaseInsensitiveContains(query) ?? false)
        }
    }

    func summary(
        for activities: [Activity]
    ) -> HistorySummary {

        StatisticsService.historySummary(
            activities: activities
        )
    }
}
