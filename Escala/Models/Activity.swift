
import Foundation
import SwiftData

enum ActivityStatus: String, CaseIterable, Hashable {
    case scheduled
    case completed
    case cancelled

    var title: String {
        switch self {
        case .scheduled:
            return "Scheduled"
        case .completed:
            return "Completed"
        case .cancelled:
            return "Cancelled"
        }
    }
}

@Model
final class Activity {

    @Attribute(.unique)
    var id: UUID

    var title: String
    var activityDescription: String
    var location: String?

    var startsAt: Date
    var endsAt: Date

    var statusRawValue: String
    var createdAt: Date

    @Relationship(
        deleteRule: .cascade,
        inverse: \Assignment.activity
    )
    var assignments: [Assignment] = []

    var status: ActivityStatus {
        get {
            ActivityStatus(rawValue: statusRawValue) ?? .scheduled
        }
        set {
            statusRawValue = newValue.rawValue
        }
    }

    init(
        title: String,
        activityDescription: String = "",
        location: String? = nil,
        startsAt: Date,
        endsAt: Date,
        status: ActivityStatus = .scheduled
    ) {
        self.id = UUID()
        self.title = title
        self.activityDescription = activityDescription
        self.location = location
        self.startsAt = startsAt
        self.endsAt = endsAt
        self.statusRawValue = status.rawValue
        self.createdAt = Date()
    }
}
