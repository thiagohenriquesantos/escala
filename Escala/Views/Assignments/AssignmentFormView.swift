
import SwiftUI
import SwiftData

struct AssignmentFormView: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    private let assignment: Assignment?
    private let viewModel = AssignmentViewModel()

    @Query(sort: \Person.name, order: .forward)
    private var people: [Person]

    @Query(sort: \Activity.startsAt, order: .forward)
    private var activities: [Activity]

    @Query(sort: \Assignment.createdAt, order: .reverse)
    private var assignments: [Assignment]

    @State private var selectedPersonID: UUID?
    @State private var selectedActivityID: UUID?
    @State private var role: String

    @State private var showError = false
    @State private var errorMessage = ""

    init(assignment: Assignment? = nil) {

        self.assignment = assignment

        _selectedPersonID = State(
            initialValue: assignment?.person.id
        )

        _selectedActivityID = State(
            initialValue: assignment?.activity.id
        )

        _role = State(
            initialValue: assignment?.role ?? ""
        )
    }

    private var availablePeople: [Person] {

        people.filter { person in
            person.isActive ||
            person.id == assignment?.person.id
        }
    }

    private var availableActivities: [Activity] {

        activities.filter { activity in
            activity.status == .scheduled ||
            activity.id == assignment?.activity.id
        }
    }

    private var canSave: Bool {

        selectedPersonID != nil &&
        selectedActivityID != nil
    }

    var body: some View {

        NavigationStack {

            Form {

                Section("Person") {

                    if availablePeople.isEmpty {

                        Text("No active people available. Add or activate a person first.")
                            .foregroundStyle(.secondary)

                    } else {

                        Picker(
                            "Select person",
                            selection: $selectedPersonID
                        ) {

                            Text("Choose a person")
                                .tag(nil as UUID?)

                            ForEach(availablePeople) { person in

                                Text(person.name)
                                    .tag(person.id as UUID?)
                            }
                        }
                    }
                }

                Section("Activity") {

                    if availableActivities.isEmpty {

                        Text("No scheduled activities available. Create an activity first.")
                            .foregroundStyle(.secondary)

                    } else {

                        Picker(
                            "Select activity",
                            selection: $selectedActivityID
                        ) {

                            Text("Choose an activity")
                                .tag(nil as UUID?)

                            ForEach(availableActivities) { activity in

                                Text(activity.title)
                                    .tag(activity.id as UUID?)
                            }
                        }
                    }
                }

                Section("Responsibility") {

                    TextField(
                        "Role (e.g. Coordinator)",
                        text: $role
                    )
                    .textInputAutocapitalization(.words)
                }

                Section {

                    Text("A person can only be assigned once to the same activity.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            .navigationTitle(
                assignment == nil
                    ? "New Assignment"
                    : "Edit Assignment"
            )

            .navigationBarTitleDisplayMode(.inline)

            .toolbar {

                ToolbarItem(placement: .cancellationAction) {

                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {

                    Button("Save") {
                        saveAssignment()
                    }
                    .disabled(!canSave)
                }
            }

            .alert(
                "Unable to save assignment",
                isPresented: $showError
            ) {

                Button("OK", role: .cancel) {}

            } message: {

                Text(errorMessage)
            }
        }
    }

    private func saveAssignment() {

        guard
            let personID = selectedPersonID,
            let activityID = selectedActivityID,
            let person = people.first(where: {
                $0.id == personID
            }),
            let activity = activities.first(where: {
                $0.id == activityID
            })
        else {

            errorMessage = "Please select a valid person and activity."
            showError = true
            return
        }

        do {

            try viewModel.saveAssignment(
                person: person,
                activity: activity,
                role: role,
                existingAssignment: assignment,
                existingAssignments: assignments,
                context: modelContext
            )

            dismiss()

        } catch {

            errorMessage = error.localizedDescription
            showError = true
        }
    }
}
