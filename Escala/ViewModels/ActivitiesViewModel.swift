
import Foundation
import SwiftData

enum ActivityFilter: String, CaseIterable, Identifiable {

    case all
    case scheduled
    case completed
    case cancelled

    var id: String {
        rawValue
    }

    var title: String {
        switch self {
        case .all: return "All"
        case .scheduled: return "Scheduled"
        case .completed: return "Completed"
        case .cancelled: return "Cancelled"
        }
    }
}

@MainActor
struct ActivitiesViewModel {

    func filteredActivities(
        from activities: [Activity],
        searchText: String,
        filter: ActivityFilter
    ) -> [Activity] {

        let normalizedSearch = searchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        return activities.filter { activity in

            let matchesFilter =
                filter == .all ||
                activity.status.rawValue == filter.rawValue

            let matchesSearch =
                normalizedSearch.isEmpty ||
                activity.title.localizedCaseInsensitiveContains(normalizedSearch) ||
                activity.activityDescription.localizedCaseInsensitiveContains(normalizedSearch) ||
                (activity.location?.localizedCaseInsensitiveContains(normalizedSearch) ?? false)

            return matchesFilter && matchesSearch
        }
    }

    func saveActivity(
        title: String,
        description: String,
        location: String,
        startsAt: Date,
        endsAt: Date,
        status: ActivityStatus,
        existingActivity: Activity?,
        context: ModelContext
    ) throws {

        try ValidationService.validateActivity(
            title: title,
            startsAt: startsAt,
            endsAt: endsAt
        )

        let normalizedTitle = title.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let normalizedDescription = description.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let normalizedLocation = location.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        if let existingActivity {

            existingActivity.title = normalizedTitle
            existingActivity.activityDescription = normalizedDescription
            existingActivity.location = normalizedLocation.isEmpty
                ? nil : normalizedLocation

            existingActivity.startsAt = startsAt
            existingActivity.endsAt = endsAt
            existingActivity.status = status

        } else {

            let activity = Activity(
                title: normalizedTitle,
                activityDescription: normalizedDescription,
                location: normalizedLocation.isEmpty
                    ? nil : normalizedLocation,
                startsAt: startsAt,
                endsAt: endsAt,
                status: status
            )

            context.insert(activity)
        }

        try context.save()
    }

    func deleteActivity(
        _ activity: Activity,
        context: ModelContext
    ) throws {

        context.delete(activity)

        try context.save()
    }
}
