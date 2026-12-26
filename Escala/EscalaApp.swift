
import SwiftUI
import SwiftData

@main
struct EscalaApp: App {

    var body: some Scene {
        WindowGroup {
            RootTabView()
        }
        .modelContainer(
            for: [
                Person.self,
                Activity.self,
                Assignment.self
            ]
        )
    }
}
