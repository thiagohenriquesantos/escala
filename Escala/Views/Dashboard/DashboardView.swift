
import SwiftUI
import SwiftData

struct DashboardView: View {

    @Query(sort: \Person.name, order: .forward)
    private var people: [Person]

    @Query(sort: \Activity.startsAt, order: .forward)
    private var activities: [Activity]

    private let viewModel = DashboardViewModel()

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private var summary: DashboardSummary {

        viewModel.makeSummary(
            people: people,
            activities: activities
        )
    }

    var body: some View {

        NavigationStack {

            ScrollView {

                VStack(alignment: .leading, spacing: 24) {

                    VStack(alignment: .leading, spacing: 5) {

                        Text("Welcome to Escala")
                            .font(.title)
                            .fontWeight(.bold)

                        Text("Your community at a glance.")
                            .foregroundStyle(.secondary)
                    }

                    LazyVGrid(
                        columns: columns,
                        spacing: 12
                    ) {

                        MetricCardView(
                            title: "Active People",
                            value: summary.activePeopleCount,
                            systemImage: "person.2.fill",
                            tint: .blue
                        )

                        MetricCardView(
                            title: "Upcoming Activities",
                            value: summary.upcomingActivitiesCount,
                            systemImage: "calendar",
                            tint: .purple
                        )

                        MetricCardView(
                            title: "Activities This Week",
                            value: summary.activitiesThisWeekCount,
                            systemImage: "calendar.badge.clock",
                            tint: .green
                        )

                        MetricCardView(
                            title: "Needs Assignments",
                            value: summary.activitiesWithoutAssignmentsCount,
                            systemImage: "person.crop.circle.badge.exclamationmark",
                            tint: .orange
                        )
                    }

                    // MARK: - Upcoming Activities

                    VStack(alignment: .leading, spacing: 14) {

                        Text("Upcoming Activities")
                            .font(.title3)
                            .fontWeight(.bold)

                        if summary.upcomingActivities.isEmpty {

                            ContentUnavailableView(
                                "No Upcoming Activities",
                                systemImage: "calendar",
                                description: Text(
                                    "Your next activities will appear here."
                                )
                            )
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)

                        } else {

                            ForEach(
                                Array(summary.upcomingActivities.prefix(3)),
                                id: \.id
                            ) { activity in

                                ActivityRowView(
                                    activity: activity
                                )

                                if activity.id != summary.upcomingActivities.prefix(3).last?.id {
                                    Divider()
                                }
                            }
                        }
                    }

                    // MARK: - Needs Attention

                    VStack(alignment: .leading, spacing: 14) {

                        HStack {

                            Text("Needs Attention")
                                .font(.title3)
                                .fontWeight(.bold)

                            Spacer()

                            Text(
                                "\(summary.activitiesWithoutAssignmentsCount)"
                            )
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(.orange)
                        }

                        if summary.activitiesWithoutAssignments.isEmpty {

                            Label(
                                "All upcoming activities have at least one assignment.",
                                systemImage: "checkmark.circle.fill"
                            )
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        } else {

                            ForEach(
                                Array(summary.activitiesWithoutAssignments.prefix(3)),
                                id: \.id
                            ) { activity in

                                HStack(spacing: 12) {

                                    Image(systemName: "exclamationmark.circle.fill")
                                        .foregroundStyle(.orange)

                                    VStack(alignment: .leading, spacing: 4) {

                                        Text(activity.title)
                                            .font(.subheadline)
                                            .fontWeight(.medium)

                                        Text(
                                            activity.startsAt.formatted(
                                                date: .abbreviated,
                                                time: .shortened
                                            )
                                        )
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    }

                                    Spacer()
                                }

                                if activity.id != summary.activitiesWithoutAssignments.prefix(3).last?.id {
                                    Divider()
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
