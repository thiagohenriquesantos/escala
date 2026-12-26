
import SwiftUI

struct DashboardView: View {

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Image(systemName: "person.3.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(.tint)

                Text("Welcome to Escala")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Organize people. Coordinate activities.")
                    .foregroundStyle(.secondary)
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .navigationTitle("Dashboard")
        }
    }
}
