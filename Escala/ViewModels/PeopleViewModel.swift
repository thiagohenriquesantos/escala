
import Foundation
import SwiftData

enum PeopleFilter: String, CaseIterable, Identifiable {

    case all
    case active
    case inactive

    var id: String {
        rawValue
    }

    var title: String {
        switch self {
        case .all:
            return "All"
        case .active:
            return "Active"
        case .inactive:
            return "Inactive"
        }
    }
}

@MainActor
struct PeopleViewModel {

    func filteredPeople(
        from people: [Person],
        searchText: String,
        filter: PeopleFilter
    ) -> [Person] {

        let normalizedSearch = searchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        return people.filter { person in

            let matchesFilter: Bool

            switch filter {
            case .all:
                matchesFilter = true
            case .active:
                matchesFilter = person.isActive
            case .inactive:
                matchesFilter = !person.isActive
            }

            let matchesSearch =
                normalizedSearch.isEmpty ||
                person.name.localizedCaseInsensitiveContains(normalizedSearch) ||
                (person.email?.localizedCaseInsensitiveContains(normalizedSearch) ?? false) ||
                (person.phone?.localizedCaseInsensitiveContains(normalizedSearch) ?? false)

            return matchesFilter && matchesSearch
        }
    }

    func savePerson(
        name: String,
        email: String,
        phone: String,
        isActive: Bool,
        existingPerson: Person?,
        context: ModelContext
    ) throws {

        try ValidationService.validatePerson(
            name: name,
            email: email
        )

        let normalizedName = name.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let normalizedEmail = email.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let normalizedPhone = phone.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        if let existingPerson {

            existingPerson.name = normalizedName
            existingPerson.email = normalizedEmail.isEmpty ? nil : normalizedEmail
            existingPerson.phone = normalizedPhone.isEmpty ? nil : normalizedPhone
            existingPerson.isActive = isActive

        } else {

            let person = Person(
                name: normalizedName,
                email: normalizedEmail.isEmpty ? nil : normalizedEmail,
                phone: normalizedPhone.isEmpty ? nil : normalizedPhone,
                isActive: isActive
            )

            context.insert(person)
        }

        try context.save()
    }

    func setActive(
        _ isActive: Bool,
        for person: Person,
        context: ModelContext
    ) throws {

        person.isActive = isActive

        try context.save()
    }

    func deletePerson(
        _ person: Person,
        context: ModelContext
    ) throws {

        context.delete(person)

        try context.save()
    }
}
