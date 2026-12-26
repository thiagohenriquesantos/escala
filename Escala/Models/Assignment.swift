
import Foundation
import SwiftData

@Model
final class Assignment {

    @Attribute(.unique)
    var id: UUID

    var role: String
    var createdAt: Date

    var person: Person
    var activity: Activity

    init(
        role: String,
        person: Person,
        activity: Activity
    ) {
        self.id = UUID()
        self.role = role
        self.createdAt = Date()
        self.person = person
        self.activity = activity
    }
}
