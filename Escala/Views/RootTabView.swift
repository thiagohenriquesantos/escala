
import SwiftUI

struct RootTabView: View {

    var body: some View {
        TabView {

            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "square.grid.2x2")
                }

            ActivitiesView()
                .tabItem {
                    Label("Activities", systemImage: "calendar")
                }

            PeopleView()
                .tabItem {
                    Label("People", systemImage: "person.2")
                }

            AssignmentsView()
                .tabItem {
                    Label("Assignments", systemImage: "list.bullet.clipboard")
                }

            HistoryView()
                .tabItem {
                    Label("History", systemImage: "clock.arrow.circlepath")
                }
        }
    }
}
