
import XCTest
@testable import Escala

@MainActor
final class StatisticsServiceTests: XCTestCase {

    func testDashboardCountsOnlyActivePeople() {

        let people = [
            Person(name: "John Doe"),
            Person(name: "Mary Smith"),
            Person(name: "Peter Johnson", isActive: false)
        ]

        let summary = StatisticsService.dashboardSummary(
            people: people,
            activities: [],
            now: Date()
        )

        XCTAssertEqual(summary.activePeopleCount, 2)
    }

    func testDashboardIncludesOnlyUpcomingScheduledActivities() {

        let now = Date()

        let upcoming = Activity(
            title: "Upcoming Meeting",
            startsAt: now.addingTimeInterval(86400),
            endsAt: now.addingTimeInterval(90000)
        )

        let past = Activity(
            title: "Past Meeting",
            startsAt: now.addingTimeInterval(-86400),
            endsAt: now.addingTimeInterval(-82800)
        )

        let cancelled = Activity(
            title: "Cancelled Meeting",
            startsAt: now.addingTimeInterval(172800),
            endsAt: now.addingTimeInterval(176400),
            status: .cancelled
        )

        let completed = Activity(
            title: "Completed Meeting",
            startsAt: now.addingTimeInterval(172800),
            endsAt: now.addingTimeInterval(176400),
            status: .completed
        )

        let summary = StatisticsService.dashboardSummary(
            people: [],
            activities: [past, cancelled, completed, upcoming],
            now: now
        )

        XCTAssertEqual(summary.upcomingActivitiesCount, 1)
        XCTAssertEqual(summary.upcomingActivities.first?.title, "Upcoming Meeting")
    }

    func testDashboardCountsActivitiesWithoutAssignments() {

        let now = Date()

        let person = Person(name: "John Doe")

        let withoutAssignment = Activity(
            title: "Meeting Without Volunteers",
            startsAt: now.addingTimeInterval(86400),
            endsAt: now.addingTimeInterval(90000)
        )

        let withAssignment = Activity(
            title: "Meeting With Volunteers",
            startsAt: now.addingTimeInterval(172800),
            endsAt: now.addingTimeInterval(176400)
        )

        _ = Assignment(
            role: "Coordinator",
            person: person,
            activity: withAssignment
        )

        let summary = StatisticsService.dashboardSummary(
            people: [person],
            activities: [withoutAssignment, withAssignment],
            now: now
        )

        XCTAssertEqual(
            summary.activitiesWithoutAssignmentsCount,
            1
        )

        XCTAssertEqual(
            summary.activitiesWithoutAssignments.first?.title,
            "Meeting Without Volunteers"
        )
    }

    func testHistoryIncludesOnlyCompletedActivities() {

        let now = Date()

        let completed = Activity(
            title: "Completed Meeting",
            startsAt: now.addingTimeInterval(-86400),
            endsAt: now.addingTimeInterval(-82800),
            status: .completed
        )

        let scheduled = Activity(
            title: "Scheduled Meeting",
            startsAt: now.addingTimeInterval(-86400),
            endsAt: now.addingTimeInterval(-82800)
        )

        let result = StatisticsService.completedActivities(
            from: [completed, scheduled],
            period: .allTime,
            now: now
        )

        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result.first?.title, "Completed Meeting")
    }

    func testHistorySummaryCountsParticipations() {

        let personOne = Person(name: "John Doe")
        let personTwo = Person(name: "Mary Smith")

        let firstActivity = Activity(
            title: "First Meeting",
            startsAt: Date(),
            endsAt: Date().addingTimeInterval(3600),
            status: .completed
        )

        let secondActivity = Activity(
            title: "Second Meeting",
            startsAt: Date(),
            endsAt: Date().addingTimeInterval(3600),
            status: .completed
        )

        _ = Assignment(
            role: "Coordinator",
            person: personOne,
            activity: firstActivity
        )

        _ = Assignment(
            role: "Reception",
            person: personTwo,
            activity: firstActivity
        )

        _ = Assignment(
            role: "Support",
            person: personOne,
            activity: secondActivity
        )

        let summary = StatisticsService.historySummary(
            activities: [firstActivity, secondActivity]
        )

        XCTAssertEqual(summary.completedActivitiesCount, 2)
        XCTAssertEqual(summary.totalParticipations, 3)
        XCTAssertEqual(summary.uniqueParticipantsCount, 2)
    }

    func testLast30DaysHistoryExcludesOlderActivities() {

        let now = Date()

        let recentActivity = Activity(
            title: "Recent Meeting",
            startsAt: now.addingTimeInterval(-10 * 86400),
            endsAt: now.addingTimeInterval(-10 * 86400 + 3600),
            status: .completed
        )

        let oldActivity = Activity(
            title: "Old Meeting",
            startsAt: now.addingTimeInterval(-60 * 86400),
            endsAt: now.addingTimeInterval(-60 * 86400 + 3600),
            status: .completed
        )

        let result = StatisticsService.completedActivities(
            from: [recentActivity, oldActivity],
            period: .last30Days,
            now: now
        )

        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result.first?.title, "Recent Meeting")
    }
}
