
import Foundation

enum AssignmentValidationError: LocalizedError, Equatable {

    case inactivePerson
    case activityNotScheduled
    case roleRequired
    case duplicateAssignment
    case historicalAssignmentLocked

    var errorDescription: String? {
        switch self {

        case .inactivePerson:
            return "Inactive people cannot receive new assignments."

        case .activityNotScheduled:
            return "Only scheduled activities can receive assignments."

        case .roleRequired:
            return "The assignment role is required."

        case .duplicateAssignment:
            return "This person is already assigned to this activity."

        case .historicalAssignmentLocked:
            return "Assignments for completed or cancelled activities cannot be changed or deleted."
        }
    }
}

enum AssignmentService {

    static func validateAssignment(
        person: Person,
        activity: Activity,
        role: String,
        existingAssignments: [Assignment],
        excludingAssignmentID: UUID? = nil
    ) throws {

        let normalizedRole = role.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard person.isActive else {
            throw AssignmentValidationError.inactivePerson
        }

        guard activity.status == .scheduled else {
            throw AssignmentValidationError.activityNotScheduled
        }

        guard !normalizedRole.isEmpty else {
            throw AssignmentValidationError.roleRequired
        }

        let isDuplicate = existingAssignments.contains { assignment in

            assignment.person.id == person.id &&
            assignment.activity.id == activity.id &&
            assignment.id != excludingAssignmentID
        }

        guard !isDuplicate else {
            throw AssignmentValidationError.duplicateAssignment
        }
    }

    static func validateCanModify(
        _ assignment: Assignment
    ) throws {

        guard assignment.activity.status == .scheduled else {
            throw AssignmentValidationError.historicalAssignmentLocked
        }

        guard assignment.person.isActive else {
            throw AssignmentValidationError.inactivePerson
        }
    }

    static func validateCanDelete(
        _ assignment: Assignment
    ) throws {

        guard assignment.activity.status == .scheduled else {
            throw AssignmentValidationError.historicalAssignmentLocked
        }
    }
}
