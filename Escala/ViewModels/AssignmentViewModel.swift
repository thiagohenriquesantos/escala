
import Foundation
import SwiftData

enum AssignmentFilter: String, CaseIterable, Identifiable {

    case all
    case scheduled
    case completed
    case cancelled

    var id: String {
        rawValue
    }

    var title: String {
        switch self {
        case .all:
            return "All"
        case .scheduled:
            return "Scheduled"
        case .completed:
            return "Completed"
        case .cancelled:
            return "Cancelled"
        }
    }
}

@MainActor
struct AssignmentViewModel {

    func filteredAssignments(
        from assignments: [Assignment],
        searchText: String,
        filter: AssignmentFilter
    ) -> [Assignment] {

        let normalizedSearch = searchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        return assignments.filter { assignment in

            let matchesFilter =
                filter == .all ||
                assignment.activity.status.rawValue == filter.rawValue

            let matchesSearch =
                normalizedSearch.isEmpty ||
                assignment.person.name.localizedCaseInsensitiveContains(normalizedSearch) ||
                assignment.activity.title.localizedCaseInsensitiveContains(normalizedSearch) ||
                assignment.role.localizedCaseInsensitiveContains(normalizedSearch)

            return matchesFilter && matchesSearch
        }
    }

    func saveAssignment(
        person: Person,
        activity: Activity,
        role: String,
        existingAssignment: Assignment?,
        existingAssignments: [Assignment],
        context: ModelContext
    ) throws {

        if let existingAssignment {
            try AssignmentService.validateCanModify(
                existingAssignment
            )
        }

        try AssignmentService.validateAssignment(
            person: person,
            activity: activity,
            role: role,
            existingAssignments: existingAssignments,
            excludingAssignmentID: existingAssignment?.id
        )

        let normalizedRole = role.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        if let existingAssignment {

            existingAssignment.person = person
            existingAssignment.activity = activity
            existingAssignment.role = normalizedRole

        } else {

            let assignment = Assignment(
                role: normalizedRole,
                person: person,
                activity: activity
            )

            context.insert(assignment)
        }

        try context.save()
    }

    func deleteAssignment(
        _ assignment: Assignment,
        context: ModelContext
    ) throws {

        try AssignmentService.validateCanDelete(assignment)

        context.delete(assignment)

        try context.save()
    }
}
