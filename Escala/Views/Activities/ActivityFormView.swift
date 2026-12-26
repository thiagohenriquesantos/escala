
import SwiftUI
import SwiftData

struct ActivityFormView: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    private let activity: Activity?
    private let viewModel = ActivitiesViewModel()

    @State private var title: String
    @State private var activityDescription: String
    @State private var location: String

    @State private var startsAt: Date
    @State private var endsAt: Date

    @State private var status: ActivityStatus

    @State private var showError = false
    @State private var errorMessage = ""

    init(activity: Activity? = nil) {

        self.activity = activity

        let initialStart = activity?.startsAt ?? Date()

        let initialEnd = activity?.endsAt ??
            Calendar.current.date(
                byAdding: .hour,
                value: 1,
                to: initialStart
            ) ?? initialStart.addingTimeInterval(3600)

        _title = State(initialValue: activity?.title ?? "")

        _activityDescription = State(
            initialValue: activity?.activityDescription ?? ""
        )

        _location = State(
            initialValue: activity?.location ?? ""
        )

        _startsAt = State(initialValue: initialStart)
        _endsAt = State(initialValue: initialEnd)

        _status = State(
            initialValue: activity?.status ?? .scheduled
        )
    }

    var body: some View {

        NavigationStack {

            Form {

                Section("Activity information") {

                    TextField("Activity title", text: $title)
                        .textInputAutocapitalization(.sentences)

                    TextField(
                        "Description",
                        text: $activityDescription,
                        axis: .vertical
                    )
                    .lineLimit(3...6)

                    TextField("Location", text: $location)
                }

                Section("Schedule") {

                    DatePicker(
                        "Starts",
                        selection: $startsAt,
                        displayedComponents: [.date, .hourAndMinute]
                    )

                    DatePicker(
                        "Ends",
                        selection: $endsAt,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                }

                Section("Status") {

                    Picker("Activity status", selection: $status) {

                        ForEach(
                            ActivityStatus.allCases,
                            id: \.self
                        ) { item in

                            Text(item.title)
                                .tag(item)
                        }
                    }
                }
            }

            .navigationTitle(
                activity == nil ? "Add Activity" : "Edit Activity"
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
                        saveActivity()
                    }
                }
            }

            .alert(
                "Unable to save",
                isPresented: $showError
            ) {

                Button("OK", role: .cancel) {}

            } message: {

                Text(errorMessage)
            }
        }
    }

    private func saveActivity() {

        do {

            try viewModel.saveActivity(
                title: title,
                description: activityDescription,
                location: location,
                startsAt: startsAt,
                endsAt: endsAt,
                status: status,
                existingActivity: activity,
                context: modelContext
            )

            dismiss()

        } catch {

            errorMessage = error.localizedDescription
            showError = true
        }
    }
}
