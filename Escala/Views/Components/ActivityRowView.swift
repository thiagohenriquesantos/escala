
import SwiftUI

struct ActivityRowView: View {

    let activity: Activity

    private var statusColor: Color {

        switch activity.status {
        case .scheduled:
            return .blue
        case .completed:
            return .green
        case .cancelled:
            return .red
        }
    }

    var body: some View {

        VStack(alignment: .leading, spacing: 9) {

            HStack(alignment: .top) {

                Text(activity.title)
                    .font(.headline)
                    .foregroundStyle(.primary)

                Spacer()

                Text(activity.status.title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(statusColor)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(statusColor.opacity(0.12))
                    .clipShape(Capsule())
            }

            if !activity.activityDescription.isEmpty {

                Text(activity.activityDescription)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Label(
                "\(activity.startsAt.formatted(date: .abbreviated, time: .shortened)) – \(activity.endsAt.formatted(date: .omitted, time: .shortened))",
                systemImage: "calendar"
            )
            .font(.caption)
            .foregroundStyle(.secondary)

            if let location = activity.location,
               !location.isEmpty {

                Label(
                    location,
                    systemImage: "mappin.and.ellipse"
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 7)
        .contentShape(Rectangle())
    }
}
