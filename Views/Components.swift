import SwiftUI

struct RoundedIcon: View {
    let color: Color
    let iconName: String

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(color)
                .frame(width: 32, height: 32)

            Text(iconName)
                .font(.system(size: 16))
        }
    }
}

struct PillBadge: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 12))
            .fontWeight(.medium)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.morandiBackground)
            .foregroundColor(.secondary)
            .clipShape(Capsule())
    }
}