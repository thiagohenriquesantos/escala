
import SwiftUI
import SwiftData

struct AssignmentsView: View {

    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Assignment.createdAt, order: .reverse)
    private var assignments: [Assignment]

    private let viewModel = AssignmentViewModel()

    @State private var searchText = ""
    @State private var selectedFilter: AssignmentFilter = .all

    @State private var selectedAssignment: Assignment?
    @State private var showingAssignmentForm = false

    @State private var assignmentToDelete: Assignment?
    @State private var showingDeleteConfirmation = false

    @State private var showError = false
    @State private var errorMessage = ""

    private var filteredAssignments: [Assignment] {

        viewModel.filteredAssignments(
            from: assignments,
            searchText: searchText,
            filter: selectedFilter
        )
    }

    var body: some View {

        NavigationStack {

            VStack(spacing: 0) {

                Picker("Filter", selection: $selectedFilter) {

                    ForEach(AssignmentFilter.allCases) { filter in

                        Text(filter.title)
                            .tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.vertical, 12)

                if assignments.isEmpty {

                    ContentUnavailableView(
                        "No Assignments Yet",
                        systemImage: "list.bullet.clipboard",
                        description: Text(
                            "Connect people to activities and assign responsibilities."
                        )
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                } else if filteredAssignments.isEmpty {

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

                        ForEach(filteredAssignments, id: \.id) { assignment in

                            AssignmentRowView(
                                assignment: assignment
                            )
                            .contentShape(Rectangle())
                            .onTapGesture {

                                if canEdit(assignment) {
                                    editAssignment(assignment)
                                }
                            }
                            .swipeActions(
                                edge: .trailing,
                                allowsFullSwipe: false
                            ) {

                                if assignment.activity.status == .scheduled {

                                    Button(role: .destructive) {

                                        assignmentToDelete = assignment
                                        showingDeleteConfirmation = true

                                    } label: {

                                        Label(
                                            "Delete",
                                            systemImage: "trash"
                                        )
                                    }
                                }
                            }
                            .swipeActions(
                                edge: .leading,
                                allowsFullSwipe: false
                            ) {

                                if canEdit(assignment) {

                                    Button {

                                        editAssignment(assignment)

                                    } label: {

                                        Label(
                                            "Edit",
                                            systemImage: "pencil"
                                        )
                                    }
                                    .tint(.blue)
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }

            .navigationTitle("Assignments")

            .searchable(
                text: $searchText,
                prompt: "Search person, activity or role"
            )

            .toolbar {

                ToolbarItem(placement: .topBarTrailing) {

                    Button {
                        addAssignment()
                    } label: {

                        Label(
                            "Add Assignment",
                            systemImage: "plus"
                        )
                    }
                }
            }

            .sheet(isPresented: $showingAssignmentForm) {

                AssignmentFormView(
                    assignment: selectedAssignment
                )
            }

            .confirmationDialog(
                "Delete this assignment?",
                isPresented: $showingDeleteConfirmation,
                titleVisibility: .visible
            ) {

                Button("Delete", role: .destructive) {

                    deleteSelectedAssignment()
                }

                Button("Cancel", role: .cancel) {

                    assignmentToDelete = nil
                }

            } message: {

                Text(
                    "Only the assignment will be deleted. The person and activity will remain."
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

    private func addAssignment() {

        selectedAssignment = nil
        showingAssignmentForm = true
    }

    private func editAssignment(_ assignment: Assignment) {

        selectedAssignment = assignment
        showingAssignmentForm = true
    }

    private func canEdit(_ assignment: Assignment) -> Bool {

        assignment.person.isActive &&
        assignment.activity.status == .scheduled
    }

    private func deleteSelectedAssignment() {

        guard let assignment = assignmentToDelete else {
            return
        }

        do {

            try viewModel.deleteAssignment(
                assignment,
                context: modelContext
            )

            assignmentToDelete = nil

        } catch {

            errorMessage = error.localizedDescription
            showError = true
        }
    }
}
