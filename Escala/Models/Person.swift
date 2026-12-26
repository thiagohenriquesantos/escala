
import Foundation
import SwiftData

@Model
final class Person {

    @Attribute(.unique)
    var id: UUID

    var name: String
    var email: String?
    var phone: String?

    var isActive: Bool
    var createdAt: Date

    @Relationship(
        deleteRule: .cascade,
        inverse: \Assignment.person
    )
    var assignments: [Assignment] = []

    init(
        name: String,
        email: String? = nil,
        phone: String? = nil,
        isActive: Bool = true
    ) {
        self.id = UUID()
        self.name = name
        self.email = email
        self.phone = phone
        self.isActive = isActive
        self.createdAt = Date()
    }
}
