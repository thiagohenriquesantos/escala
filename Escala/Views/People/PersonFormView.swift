
import SwiftUI
import SwiftData

struct PersonFormView: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    private let person: Person?
    private let viewModel = PeopleViewModel()

    @State private var name: String
    @State private var email: String
    @State private var phone: String
    @State private var isActive: Bool

    @State private var showError = false
    @State private var errorMessage = ""

    init(person: Person? = nil) {

        self.person = person

        _name = State(initialValue: person?.name ?? "")
        _email = State(initialValue: person?.email ?? "")
        _phone = State(initialValue: person?.phone ?? "")
        _isActive = State(initialValue: person?.isActive ?? true)
    }

    var body: some View {

        NavigationStack {

            Form {

                Section("Personal information") {

                    TextField("Full name", text: $name)
                        .textContentType(.name)
                        .textInputAutocapitalization(.words)

                    TextField("Email address", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    TextField("Phone number", text: $phone)
                        .keyboardType(.phonePad)
                        .textContentType(.telephoneNumber)
                }

                Section("Membership status") {

                    Toggle("Active member", isOn: $isActive)
                }
            }

            .navigationTitle(
                person == nil ? "Add Person" : "Edit Person"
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
                        savePerson()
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

    private func savePerson() {

        do {

            try viewModel.savePerson(
                name: name,
                email: email,
                phone: phone,
                isActive: isActive,
                existingPerson: person,
                context: modelContext
            )

            dismiss()

        } catch {

            errorMessage = error.localizedDescription
            showError = true
        }
    }
}
