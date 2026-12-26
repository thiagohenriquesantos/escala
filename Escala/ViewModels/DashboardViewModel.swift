
import Foundation

@MainActor
struct DashboardViewModel {

    func makeSummary(
        people: [Person],
        activities: [Activity],
        now: Date = Date()
    ) -> DashboardSummary {

        StatisticsService.dashboardSummary(
            people: people,
            activities: activities,
            now: now
        )
    }
}
