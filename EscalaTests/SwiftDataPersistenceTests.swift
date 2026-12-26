
import XCTest
import SwiftData
@testable import Escala

@MainActor
final class SwiftDataPersistenceTests: XCTestCase {

    private func makeContainer() throws -> ModelContainer {

        let schema = Schema([
            Person.self,
            Activity.self,
            Assignment.self
        ])

        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: true
        )

        return try ModelContainer(
            for: schema,
            configurations: [configuration]
        )
    }

    // MARK: - Persistence

    func testAssignmentPersistsRelationships() throws {

        let container = try makeContainer()
        let context = ModelContext(container)

        let start = Date()

        let person = Person(
            name: "John Doe",
            email: "john@example.com"
        )

        let activity = Activity(
            title: "Community Meeting",
            startsAt: start,
            endsAt: start.addingTimeInterval(3600)
        )

        let assignment = Assignment(
            role: "Coordinator",
            person: person,
            activity: activity
        )

        context.insert(person)
        context.insert(activity)
        context.insert(assignment)

        try context.save()

        let fetchedAssignments = try context.fetch(
            FetchDescriptor<Assignment>()
        )

        XCTAssertEqual(fetchedAssignments.count, 1)

        XCTAssertEqual(
            fetchedAssignments.first?.role,
            "Coordinator"
        )

        XCTAssertEqual(
            fetchedAssignments.first?.person.name,
            "John Doe"
        )

        XCTAssertEqual(
            fetchedAssignments.first?.activity.title,
            "Community Meeting"
        )
    }

    // MARK: - Cascade Deletion

    func testDeletingPersonRemovesRelatedAssignments() throws {

        let container = try makeContainer()
        let context = ModelContext(container)

        let start = Date()

        let person = Person(
            name: "Mary Smith"
        )

        let activity = Activity(
            title: "Youth Gathering",
            startsAt: start,
            endsAt: start.addingTimeInterval(3600)
        )

        let assignment = Assignment(
            role: "Reception",
            person: person,
            activity: activity
        )

        context.insert(person)
        context.insert(activity)
        context.insert(assignment)

        try context.save()

        context.delete(person)

        try context.save()

        let remainingAssignments = try context.fetch(
            FetchDescriptor<Assignment>()
        )

        XCTAssertTrue(remainingAssignments.isEmpty)
    }

    func testDeletingActivityRemovesRelatedAssignments() throws {

        let container = try makeContainer()
        let context = ModelContext(container)

        let start = Date()

        let person = Person(
            name: "Peter Johnson"
        )

        let activity = Activity(
            title: "Saturday Meeting",
            startsAt: start,
            endsAt: start.addingTimeInterval(3600)
        )

        let assignment = Assignment(
            role: "Support",
            person: person,
            activity: activity
        )

        context.insert(person)
        context.insert(activity)
        context.insert(assignment)

        try context.save()

        context.delete(activity)

        try context.save()

        let remainingAssignments = try context.fetch(
            FetchDescriptor<Assignment>()
        )

        XCTAssertTrue(remainingAssignments.isEmpty)
    }
}
