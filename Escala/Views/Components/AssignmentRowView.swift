
import SwiftUI

struct AssignmentRowView: View {

    let assignment: Assignment

    private var statusColor: Color {
        switch assignment.activity.status {
        case .scheduled:
            return .blue
        case .completed:
            return .green
        case .cancelled:
            return .red
        }
    }

    var body: some View {

        VStack(alignment: .leading, spacing: 10) {

            HStack(alignment: .center) {

                Text(assignment.role)
                    .font(.headline)

                Spacer()

                Text(assignment.activity.status.title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(statusColor)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(statusColor.opacity(0.12))
                    .clipShape(Capsule())
            }

            Label(
                assignment.person.name,
                systemImage: "person"
            )
            .font(.subheadline)

            Label(
                assignment.activity.title,
                systemImage: "calendar"
            )
            .font(.subheadline)
            .foregroundStyle(.secondary)

            Text(
                assignment.activity.startsAt.formatted(
                    date: .abbreviated,
                    time: .shortened
                )
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 7)
        .contentShape(Rectangle())
    }
}
