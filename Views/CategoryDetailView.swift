import SwiftUI

struct CategoryDetailView: View {
    let statistics: [TimeStatistics]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if statistics.isEmpty {
                Text("暂无数据")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 12)
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(statistics.enumerated()), id: \.element) { index, stat in
                        let isSmallValue = stat.totalHours < 0.1

                        CategoryListItem(
                            icon: IconMapper.icon(for: stat.calendarTitle),
                            color: IconMapper.color(for: stat.calendarTitle),
                            label: stat.calendarTitle,
                            time: formatTime(stat),
                            count: stat.eventCount,
                            isDimmed: isSmallValue,
                            index: index
                        )
                    }
                }
                .padding(.horizontal, 24)
            }
        }
    }

    private func formatTime(_ stat: TimeStatistics) -> String {
        let hours = Int(stat.totalHours)
        let minutes = stat.totalMinutes % 60
        if hours > 0 && minutes > 0 {
            return "\(hours)h \(minutes)m"
        } else if hours > 0 {
            return "\(hours)h"
        } else if minutes > 0 {
            return "\(minutes)m"
        } else {
            return "< 1m"
        }
    }
}

struct CategoryListItem: View {
    let icon: String
    let color: Color
    let label: String
    let time: String
    let count: Int
    let isDimmed: Bool
    let index: Int

    var body: some View {
        HStack(spacing: 0) {
            HStack(spacing: 12) {
                RoundedIcon(color: color, iconName: icon)

                Text(label)
                    .font(.system(size: 14))
                    .fontWeight(.medium)
                    .foregroundColor(isDimmed ? .secondary : .primary)
                    .lineLimit(1)
            }

            Spacer()

            HStack(spacing: 8) {
                Text(time)
                    .font(.system(size: 14, design: .monospaced))
                    .foregroundColor(isDimmed ? .secondary : .primary)
                    .frame(minWidth: 60, alignment: .trailing)

                PillBadge(text: "\(count)次")
            }
        }
        .padding(.vertical, 8)
        .opacity(isDimmed ? 0.6 : 1.0)
        .animation(.easeInOut(duration: 0.3).delay(Double(index) * 0.1), value: index)
    }
}
