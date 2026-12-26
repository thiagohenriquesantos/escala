
import XCTest
@testable import Escala

final class PersonValidationServiceTests: XCTestCase {

    func testValidPersonDoesNotThrow() {

        XCTAssertNoThrow(
            try ValidationService.validatePerson(
                name: "John Doe",
                email: "john@example.com"
            )
        )
    }

    func testEmptyNameThrowsError() {

        XCTAssertThrowsError(
            try ValidationService.validatePerson(
                name: "   ",
                email: "john@example.com"
            )
        ) { error in

            XCTAssertEqual(
                error as? PersonValidationError,
                .nameRequired
            )
        }
    }

    func testInvalidEmailThrowsError() {

        XCTAssertThrowsError(
            try ValidationService.validatePerson(
                name: "John Doe",
                email: "invalid-email"
            )
        ) { error in

            XCTAssertEqual(
                error as? PersonValidationError,
                .invalidEmail
            )
        }
    }

    func testEmptyEmailIsAllowed() {

        XCTAssertNoThrow(
            try ValidationService.validatePerson(
                name: "John Doe",
                email: ""
            )
        )
    }
}
