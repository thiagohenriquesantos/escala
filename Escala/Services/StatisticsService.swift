
import Foundation

struct DashboardSummary {

    let activePeopleCount: Int
    let upcomingActivitiesCount: Int
    let activitiesThisWeekCount: Int
    let activitiesWithoutAssignmentsCount: Int

    let upcomingActivities: [Activity]
    let activitiesWithoutAssignments: [Activity]
}

struct HistorySummary {

    let completedActivitiesCount: Int
    let totalParticipations: Int
    let uniqueParticipantsCount: Int
}

@MainActor
enum StatisticsService {

    // MARK: - Dashboard

    static func dashboardSummary(
        people: [Person],
        activities: [Activity],
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> DashboardSummary {

        let activePeopleCount = people.filter {
            $0.isActive
        }.count

        let upcomingActivities = activities
            .filter { activity in

                activity.status == .scheduled &&
                activity.startsAt >= now
            }
            .sorted {
                $0.startsAt < $1.startsAt
            }

        let weekInterval = calendar.dateInterval(
            of: .weekOfYear,
            for: now
        )

        let activitiesThisWeekCount = activities.filter { activity in

            guard activity.status != .cancelled else {
                return false
            }

            guard let weekInterval else {
                return false
            }

            return weekInterval.contains(activity.startsAt)
        }.count

        let activitiesWithoutAssignments = upcomingActivities.filter {
            $0.assignments.isEmpty
        }

        return DashboardSummary(

            activePeopleCount: activePeopleCount,

            upcomingActivitiesCount: upcomingActivities.count,

            activitiesThisWeekCount: activitiesThisWeekCount,

            activitiesWithoutAssignmentsCount:
                activitiesWithoutAssignments.count,

            upcomingActivities: upcomingActivities,

            activitiesWithoutAssignments:
                activitiesWithoutAssignments
        )
    }

    // MARK: - History

    static func completedActivities(
        from activities: [Activity],
        period: HistoryPeriod,
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> [Activity] {

        let startDate: Date?

        switch period {

        case .allTime:

            startDate = nil

        case .last30Days:

            startDate = calendar.date(
                byAdding: .day,
                value: -30,
                to: now
            )

        case .last90Days:

            startDate = calendar.date(
                byAdding: .day,
                value: -90,
                to: now
            )

        case .thisYear:

            startDate = calendar.dateInterval(
                of: .year,
                for: now
            )?.start
        }

        return activities
            .filter { activity in

                guard activity.status == .completed else {
                    return false
                }

                // Future activities must never appear in history.
                guard activity.startsAt <= now else {
                    return false
                }

                guard let startDate else {
                    return true
                }

                return activity.startsAt >= startDate
            }
            .sorted {
                $0.startsAt > $1.startsAt
            }
    }

    // MARK: - History Statistics

    static func historySummary(
        activities: [Activity]
    ) -> HistorySummary {

        let totalParticipations = activities.reduce(0) {
            $0 + $1.assignments.count
        }

        let uniqueParticipants = Set(
            activities.flatMap { activity in

                activity.assignments.map {
                    $0.person.id
                }
            }
        )

        return HistorySummary(

            completedActivitiesCount: activities.count,

            totalParticipations: totalParticipations,

            uniqueParticipantsCount: uniqueParticipants.count
        )
    }
}
