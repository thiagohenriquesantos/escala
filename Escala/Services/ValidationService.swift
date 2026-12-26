
import Foundation

enum PersonValidationError: LocalizedError, Equatable {

    case nameRequired
    case invalidEmail

    var errorDescription: String? {
        switch self {
        case .nameRequired:
            return "The person's name is required."
        case .invalidEmail:
            return "Please enter a valid email address."
        }
    }
}

enum ActivityValidationError: LocalizedError, Equatable {

    case titleRequired
    case invalidDateRange

    var errorDescription: String? {
        switch self {
        case .titleRequired:
            return "The activity title is required."
        case .invalidDateRange:
            return "The end date and time must be after the start."
        }
    }
}

enum ValidationService {

    static func validatePerson(
        name: String,
        email: String
    ) throws {

        let normalizedName = name.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let normalizedEmail = email.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !normalizedName.isEmpty else {
            throw PersonValidationError.nameRequired
        }

        if !normalizedEmail.isEmpty {

            let pattern =
                #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#

            let isValid = normalizedEmail.range(
                of: pattern,
                options: .regularExpression
            ) != nil

            guard isValid else {
                throw PersonValidationError.invalidEmail
            }
        }
    }

    static func validateActivity(
        title: String,
        startsAt: Date,
        endsAt: Date
    ) throws {

        let normalizedTitle = title.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !normalizedTitle.isEmpty else {
            throw ActivityValidationError.titleRequired
        }

        guard endsAt > startsAt else {
            throw ActivityValidationError.invalidDateRange
        }
    }
}
