import SwiftUI

struct RoundedIcon: View {
    let color: Color
    let iconName: String

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6)
                .fill(color)
                .frame(width: 28, height: 28)

            Image(systemName: iconName)
                .font(.system(size: 14))
                .foregroundColor(.white)
        }
    }
}

struct PillBadge: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 10, weight: .medium))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Color.secondary.opacity(0.1))
            .foregroundColor(.secondary)
            .clipShape(Capsule())
    }
}