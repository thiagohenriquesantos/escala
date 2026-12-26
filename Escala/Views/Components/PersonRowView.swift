
import SwiftUI

struct PersonRowView: View {

    let person: Person

    var body: some View {

        HStack(spacing: 12) {

            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 38))
                .foregroundStyle(
                    person.isActive ? Color.accentColor : Color.secondary
                )

            VStack(alignment: .leading, spacing: 5) {

                Text(person.name)
                    .font(.headline)

                if let email = person.email {
                    Text(email)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else if let phone = person.phone {
                    Text(phone)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    Text("No contact information")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            if !person.isActive {
                Text("Inactive")
                    .font(.caption)
                    .fontWeight(.medium)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.gray.opacity(0.15))
                    .clipShape(Capsule())
            }
        }
        .padding(.vertical, 5)
        .contentShape(Rectangle())
    }
}
