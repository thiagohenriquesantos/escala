
import SwiftUI
import SwiftData

struct ActivitiesView: View {

    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Activity.startsAt, order: .forward)
    private var activities: [Activity]

    private let viewModel = ActivitiesViewModel()

    @State private var searchText = ""
    @State private var selectedFilter: ActivityFilter = .all

    @State private var selectedActivity: Activity?
    @State private var showingActivityForm = false

    @State private var activityToDelete: Activity?
    @State private var showingDeleteConfirmation = false

    @State private var showError = false
    @State private var errorMessage = ""

    private var filteredActivities: [Activity] {

        viewModel.filteredActivities(
            from: activities,
            searchText: searchText,
            filter: selectedFilter
        )
    }

    var body: some View {

        NavigationStack {

            VStack(spacing: 0) {

                Picker("Filter", selection: $selectedFilter) {

                    ForEach(ActivityFilter.allCases) { filter in

                        Text(filter.title)
                            .tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.vertical, 12)

                if activities.isEmpty {

                    ContentUnavailableView(
                        "No Activities Yet",
                        systemImage: "calendar",
                        description: Text(
                            "Create your first community activity."
                        )
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                } else if filteredActivities.isEmpty {

                    ContentUnavailableView(
                        "No Results",
                        systemImage: "magnifyingglass",
                        description: Text(
                            "Try another search or filter."
                        )
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                } else {

                    List {

                        ForEach(filteredActivities, id: \.id) { activity in

                            Button {
                                editActivity(activity)
                            } label: {
                                ActivityRowView(activity: activity)
                            }
                            .buttonStyle(.plain)

                            .swipeActions(
                                edge: .trailing,
                                allowsFullSwipe: false
                            ) {

                                Button(role: .destructive) {

                                    activityToDelete = activity
                                    showingDeleteConfirmation = true

                                } label: {

                                    Label(
                                        "Delete",
                                        systemImage: "trash"
                                    )
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }

            .navigationTitle("Activities")

            .searchable(
                text: $searchText,
                prompt: "Search title, description or location"
            )

            .toolbar {

                ToolbarItem(placement: .topBarTrailing) {

                    Button {
                        addActivity()
                    } label: {

                        Label(
                            "Add Activity",
                            systemImage: "plus"
                        )
                    }
                }
            }

            .sheet(isPresented: $showingActivityForm) {

                ActivityFormView(activity: selectedActivity)
            }

            .confirmationDialog(
                "Delete this activity?",
                isPresented: $showingDeleteConfirmation,
                titleVisibility: .visible
            ) {

                Button("Delete", role: .destructive) {

                    deleteSelectedActivity()
                }

                Button("Cancel", role: .cancel) {

                    activityToDelete = nil
                }

            } message: {

                Text(
                    "This action will also delete all assignments related to this activity."
                )
            }

            .alert(
                "Something went wrong",
                isPresented: $showError
            ) {

                Button("OK", role: .cancel) {}

            } message: {

                Text(errorMessage)
            }
        }
    }

    // MARK: - Actions

    private func addActivity() {

        selectedActivity = nil
        showingActivityForm = true
    }

    private func editActivity(_ activity: Activity) {

        selectedActivity = activity
        showingActivityForm = true
    }

    private func deleteSelectedActivity() {

        guard let activity = activityToDelete else {
            return
        }

        do {

            try viewModel.deleteActivity(
                activity,
                context: modelContext
            )

            activityToDelete = nil

        } catch {

            errorMessage = error.localizedDescription
            showError = true
        }
    }
}
