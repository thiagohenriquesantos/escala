
import SwiftUI
import SwiftData

struct PeopleView: View {

    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Person.name, order: .forward)
    private var people: [Person]

    private let viewModel = PeopleViewModel()

    @State private var searchText = ""
    @State private var selectedFilter: PeopleFilter = .all

    @State private var selectedPerson: Person?
    @State private var showingPersonForm = false

    @State private var personToDelete: Person?
    @State private var showingDeleteConfirmation = false

    @State private var showError = false
    @State private var errorMessage = ""

    private var filteredPeople: [Person] {

        viewModel.filteredPeople(
            from: people,
            searchText: searchText,
            filter: selectedFilter
        )
    }

    var body: some View {

        NavigationStack {

            VStack(spacing: 0) {

                Picker("Filter", selection: $selectedFilter) {

                    ForEach(PeopleFilter.allCases) { filter in

                        Text(filter.title)
                            .tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .padding()

                if people.isEmpty {

                    ContentUnavailableView(
                        "No People Yet",
                        systemImage: "person.2",
                        description: Text(
                            "Add your first community member."
                        )
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                } else if filteredPeople.isEmpty {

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

                        ForEach(filteredPeople, id: \.id) { person in

                            Button {
                                editPerson(person)
                            } label: {
                                PersonRowView(person: person)
                            }
                            .buttonStyle(.plain)

                            .swipeActions(
                                edge: .trailing,
                                allowsFullSwipe: false
                            ) {

                                Button(role: .destructive) {

                                    personToDelete = person
                                    showingDeleteConfirmation = true

                                } label: {

                                    Label(
                                        "Delete",
                                        systemImage: "trash"
                                    )
                                }
                            }

                            .swipeActions(
                                edge: .leading,
                                allowsFullSwipe: false
                            ) {

                                Button {

                                    toggleActiveStatus(for: person)

                                } label: {

                                    Label(
                                        person.isActive ? "Deactivate" : "Activate",
                                        systemImage: person.isActive
                                            ? "pause.circle"
                                            : "checkmark.circle"
                                    )
                                }
                                .tint(
                                    person.isActive ? .orange : .green
                                )
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }

            .navigationTitle("People")

            .searchable(
                text: $searchText,
                prompt: "Search name, email or phone"
            )

            .toolbar {

                ToolbarItem(placement: .topBarTrailing) {

                    Button {
                        addPerson()
                    } label: {
                        Label("Add Person", systemImage: "plus")
                    }
                }
            }

            .sheet(isPresented: $showingPersonForm) {

                PersonFormView(person: selectedPerson)
            }

            .confirmationDialog(
                "Delete this person?",
                isPresented: $showingDeleteConfirmation,
                titleVisibility: .visible
            ) {

                Button("Delete", role: .destructive) {

                    deleteSelectedPerson()
                }

                Button("Cancel", role: .cancel) {
                    personToDelete = nil
                }

            } message: {

                Text(
                    "The person's related assignments will also be deleted."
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

    private func addPerson() {

        selectedPerson = nil
        showingPersonForm = true
    }

    private func editPerson(_ person: Person) {

        selectedPerson = person
        showingPersonForm = true
    }

    private func toggleActiveStatus(for person: Person) {

        do {

            try viewModel.setActive(
                !person.isActive,
                for: person,
                context: modelContext
            )

        } catch {

            presentError(error)
        }
    }

    private func deleteSelectedPerson() {

        guard let person = personToDelete else {
            return
        }

        do {

            try viewModel.deletePerson(
                person,
                context: modelContext
            )

            personToDelete = nil

        } catch {

            presentError(error)
        }
    }

    private func presentError(_ error: Error) {

        errorMessage = error.localizedDescription
        showError = true
    }
}
