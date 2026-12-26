
import SwiftUI

struct MetricCardView: View {

    let title: String
    let value: Int
    let systemImage: String
    let tint: Color

    var body: some View {

        VStack(alignment: .leading, spacing: 12) {

            Image(systemName: systemImage)
                .font(.title2)
                .foregroundStyle(tint)

            Text("\(value)")
                .font(.system(
                    size: 28,
                    weight: .bold,
                    design: .rounded
                ))
                .contentTransition(.numericText())

            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            Color.secondary.opacity(0.08),
            in: RoundedRectangle(cornerRadius: 16)
        )
    }
}
