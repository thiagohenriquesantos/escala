
import SwiftUI
import SwiftData

struct HistoryView: View {

    @Query(sort: \Activity.startsAt, order: .reverse)
    private var activities: [Activity]

    private let viewModel = HistoryViewModel()

    @State private var selectedPeriod: HistoryPeriod = .allTime
    @State private var searchText = ""

    @State private var selectedActivity: Activity?
    @State private var showingDetails = false

    private var periodActivities: [Activity] {

        viewModel.activities(
            from: activities,
            period: selectedPeriod
        )
    }

    private var filteredActivities: [Activity] {

        viewModel.filteredActivities(
            from: periodActivities,
            searchText: searchText
        )
    }

    private var summary: HistorySummary {

        viewModel.summary(
            for: periodActivities
        )
    }

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {

        NavigationStack {

            List {

                // MARK: - Statistics

                Section("Overview") {

                    LazyVGrid(
                        columns: columns,
                        spacing: 12
                    ) {

                        MetricCardView(
                            title: "Completed Activities",
                            value: summary.completedActivitiesCount,
                            systemImage: "checkmark.circle.fill",
                            tint: .green
                        )

                        MetricCardView(
                            title: "Total Participations",
                            value: summary.totalParticipations,
                            systemImage: "person.2.fill",
                            tint: .blue
                        )

                        MetricCardView(
                            title: "People Involved",
                            value: summary.uniqueParticipantsCount,
                            systemImage: "person.3.fill",
                            tint: .purple
                        )
                    }
                    .padding(.vertical, 8)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                }

                // MARK: - Completed Activities

                Section("Completed Activities") {

                    if filteredActivities.isEmpty {

                        ContentUnavailableView(
                            searchText.isEmpty
                                ? "No Completed Activities"
                                : "No Results",
                            systemImage: "clock.arrow.circlepath",
                            description: Text(
                                searchText.isEmpty
                                    ? "Completed activities will appear here."
                                    : "Try another search or period."
                            )
                        )
                        .frame(maxWidth: .infinity)
                        .listRowSeparator(.hidden)

                    } else {

                        ForEach(
                            filteredActivities,
                            id: \.id
                        ) { activity in

                            Button {

                                selectedActivity = activity
                                showingDetails = true

                            } label: {

                                VStack(alignment: .leading, spacing: 10) {

                                    ActivityRowView(
                                        activity: activity
                                    )

                                    Label(
                                        "\(activity.assignments.count) participations",
                                        systemImage: "person.2"
                                    )
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                }
                                .padding(.vertical, 5)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            .listStyle(.insetGrouped)

            .navigationTitle("History")

            .searchable(
                text: $searchText,
                prompt: "Search completed activities"
            )

            .toolbar {

                ToolbarItem(placement: .topBarTrailing) {

                    Menu {

                        Picker(
                            "Period",
                            selection: $selectedPeriod
                        ) {

                            ForEach(HistoryPeriod.allCases) { period in

                                Text(period.title)
                                    .tag(period)
                            }
                        }

                    } label: {

                        Label(
                            selectedPeriod.title,
                            systemImage: "calendar"
                        )
                    }
                }
            }

            .sheet(isPresented: $showingDetails) {

                if let selectedActivity {

                    CompletedActivityDetailView(
                        activity: selectedActivity
                    )
                }
            }
        }
    }
}
