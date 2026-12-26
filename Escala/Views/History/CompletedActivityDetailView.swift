
import SwiftUI

struct CompletedActivityDetailView: View {

    @Environment(\.dismiss) private var dismiss

    let activity: Activity

    private var sortedAssignments: [Assignment] {

        activity.assignments.sorted {
            $0.person.name.localizedStandardCompare(
                $1.person.name
            ) == .orderedAscending
        }
    }

    var body: some View {

        NavigationStack {

            List {

                Section("Activity Information") {

                    LabeledContent(
                        "Date",
                        value: activity.startsAt.formatted(
                            date: .complete,
                            time: .omitted
                        )
                    )

                    LabeledContent(
                        "Start",
                        value: activity.startsAt.formatted(
                            date: .omitted,
                            time: .shortened
                        )
                    )

                    LabeledContent(
                        "End",
                        value: activity.endsAt.formatted(
                            date: .omitted,
                            time: .shortened
                        )
                    )

                    if let location = activity.location,
                       !location.isEmpty {

                        LabeledContent(
                            "Location",
                            value: location
                        )
                    }

                    if !activity.activityDescription.isEmpty {

                        VStack(alignment: .leading, spacing: 6) {

                            Text("Description")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Text(activity.activityDescription)
                        }
                    }
                }

                Section(
                    "Participants (\(sortedAssignments.count))"
                ) {

                    if sortedAssignments.isEmpty {

                        ContentUnavailableView(
                            "No Participants",
                            systemImage: "person.2",
                            description: Text(
                                "This activity was completed without recorded assignments."
                            )
                        )

                    } else {

                        ForEach(
                            sortedAssignments,
                            id: \.id
                        ) { assignment in

                            HStack(spacing: 12) {

                                Image(
                                    systemName: "person.crop.circle.fill"
                                )
                                .font(.title2)
                                .foregroundStyle(.secondary)

                                VStack(alignment: .leading, spacing: 4) {

                                    Text(assignment.person.name)
                                        .font(.headline)

                                    Text(assignment.role)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }

            .navigationTitle(activity.title)
            .navigationBarTitleDisplayMode(.inline)

            .toolbar {

                ToolbarItem(placement: .confirmationAction) {

                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}
