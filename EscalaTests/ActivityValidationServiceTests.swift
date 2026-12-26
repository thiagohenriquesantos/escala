
import XCTest
@testable import Escala

final class ActivityValidationServiceTests: XCTestCase {

    func testValidActivityDoesNotThrow() {

        let start = Date()
        let end = start.addingTimeInterval(3600)

        XCTAssertNoThrow(
            try ValidationService.validateActivity(
                title: "Community Meeting",
                startsAt: start,
                endsAt: end
            )
        )
    }

    func testEmptyTitleThrowsError() {

        let start = Date()
        let end = start.addingTimeInterval(3600)

        XCTAssertThrowsError(
            try ValidationService.validateActivity(
                title: "   ",
                startsAt: start,
                endsAt: end
            )
        ) { error in

            XCTAssertEqual(
                error as? ActivityValidationError,
                .titleRequired
            )
        }
    }

    func testEndBeforeStartThrowsError() {

        let start = Date()
        let end = start.addingTimeInterval(-3600)

        XCTAssertThrowsError(
            try ValidationService.validateActivity(
                title: "Community Meeting",
                startsAt: start,
                endsAt: end
            )
        ) { error in

            XCTAssertEqual(
                error as? ActivityValidationError,
                .invalidDateRange
            )
        }
    }

    func testStartAndEndAtSameTimeThrowsError() {

        let date = Date()

        XCTAssertThrowsError(
            try ValidationService.validateActivity(
                title: "Community Meeting",
                startsAt: date,
                endsAt: date
            )
        ) { error in

            XCTAssertEqual(
                error as? ActivityValidationError,
                .invalidDateRange
            )
        }
    }

    func testActivityWithWhitespaceTitleThrowsError() {

        let start = Date()
        let end = start.addingTimeInterval(3600)

        XCTAssertThrowsError(
            try ValidationService.validateActivity(
                title: "     ",
                startsAt: start,
                endsAt: end
            )
        )
    }
}
