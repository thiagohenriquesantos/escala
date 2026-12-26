
import XCTest
@testable import Escala

final class AssignmentServiceTests: XCTestCase {

    private func makePerson(
        isActive: Bool = true
    ) -> Person {

        Person(
            name: "John Doe",
            isActive: isActive
        )
    }

    private func makeActivity(
        status: ActivityStatus = .scheduled
    ) -> Activity {

        let start = Date()

        return Activity(
            title: "Community Meeting",
            startsAt: start,
            endsAt: start.addingTimeInterval(3600),
            status: status
        )
    }

    func testValidAssignmentDoesNotThrow() {

        let person = makePerson()
        let activity = makeActivity()

        XCTAssertNoThrow(
            try AssignmentService.validateAssignment(
                person: person,
                activity: activity,
                role: "Coordinator",
                existingAssignments: []
            )
        )
    }

    func testInactivePersonCannotBeAssigned() {

        let person = makePerson(isActive: false)
        let activity = makeActivity()

        XCTAssertThrowsError(
            try AssignmentService.validateAssignment(
                person: person,
                activity: activity,
                role: "Coordinator",
                existingAssignments: []
            )
        ) { error in

            XCTAssertEqual(
                error as? AssignmentValidationError,
                .inactivePerson
            )
        }
    }

    func testCancelledActivityCannotReceiveAssignment() {

        let person = makePerson()
        let activity = makeActivity(status: .cancelled)

        XCTAssertThrowsError(
            try AssignmentService.validateAssignment(
                person: person,
                activity: activity,
                role: "Coordinator",
                existingAssignments: []
            )
        ) { error in

            XCTAssertEqual(
                error as? AssignmentValidationError,
                .activityNotScheduled
            )
        }
    }

    func testCompletedActivityCannotReceiveAssignment() {

        let person = makePerson()
        let activity = makeActivity(status: .completed)

        XCTAssertThrowsError(
            try AssignmentService.validateAssignment(
                person: person,
                activity: activity,
                role: "Coordinator",
                existingAssignments: []
            )
        ) { error in

            XCTAssertEqual(
                error as? AssignmentValidationError,
                .activityNotScheduled
            )
        }
    }

    func testEmptyRoleThrowsError() {

        let person = makePerson()
        let activity = makeActivity()

        XCTAssertThrowsError(
            try AssignmentService.validateAssignment(
                person: person,
                activity: activity,
                role: "   ",
                existingAssignments: []
            )
        ) { error in

            XCTAssertEqual(
                error as? AssignmentValidationError,
                .roleRequired
            )
        }
    }

    func testDuplicateAssignmentThrowsError() {

        let person = makePerson()
        let activity = makeActivity()

        let existingAssignment = Assignment(
            role: "Reception",
            person: person,
            activity: activity
        )

        XCTAssertThrowsError(
            try AssignmentService.validateAssignment(
                person: person,
                activity: activity,
                role: "Coordinator",
                existingAssignments: [existingAssignment]
            )
        ) { error in

            XCTAssertEqual(
                error as? AssignmentValidationError,
                .duplicateAssignment
            )
        }
    }

    func testExistingAssignmentCanBeEditedWithoutFalseDuplicate() {

        let person = makePerson()
        let activity = makeActivity()

        let existingAssignment = Assignment(
            role: "Reception",
            person: person,
            activity: activity
        )

        XCTAssertNoThrow(
            try AssignmentService.validateAssignment(
                person: person,
                activity: activity,
                role: "Coordinator",
                existingAssignments: [existingAssignment],
                excludingAssignmentID: existingAssignment.id
            )
        )
    }

    func testSamePersonCanBeAssignedToDifferentActivities() {

        let person = makePerson()

        let firstActivity = makeActivity()
        let secondActivity = Activity(
            title: "Youth Gathering",
            startsAt: Date().addingTimeInterval(86400),
            endsAt: Date().addingTimeInterval(90000)
        )

        let existingAssignment = Assignment(
            role: "Coordinator",
            person: person,
            activity: firstActivity
        )

        XCTAssertNoThrow(
            try AssignmentService.validateAssignment(
                person: person,
                activity: secondActivity,
                role: "Support",
                existingAssignments: [existingAssignment]
            )
        )
    }
}
