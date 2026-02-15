import SwiftUI

struct TimeRangeSelector: View {
    @Binding var selectedRange: TimeRange

    var body: some View {
        HStack(spacing: 2) {
            ForEach(TimeRange.allCases, id: \.self) { range in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        selectedRange = range
                    }
                }) {
                    Text(range.displayName)
                        .font(.system(size: 14))
                        .fontWeight(.medium)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(selectedRange == range ? Color.white : Color.clear)
                        .foregroundColor(selectedRange == range ? Color.blue : Color.secondary)
                        .cornerRadius(100)
                }
                .buttonStyle(.plain)
            }
        }
        .background(Color.morandiBackground)
        .cornerRadius(100)
    }
}
