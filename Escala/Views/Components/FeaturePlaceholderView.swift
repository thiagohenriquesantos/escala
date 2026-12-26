
import SwiftUI

struct FeaturePlaceholderView: View {

    let title: String
    let subtitle: String
    let systemImage: String

    var body: some View {
        NavigationStack {
            ContentUnavailableView(
                title,
                systemImage: systemImage,
                description: Text(subtitle)
            )
            .navigationTitle(title)
        }
    }
}
