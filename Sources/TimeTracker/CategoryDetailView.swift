import SwiftUI

struct CategoryDetailView: View {
    let statistics: [TimeStatistics]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("分类详情")
                .font(.subheadline)

            if statistics.isEmpty {
                Text("暂无数据")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 12)
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(statistics.enumerated()), id: \.element.calendarTitle) { index, stat in
                        HStack(spacing: 8) {
                            Circle()
                                .fill(Color(hex: stat.calendarColor))
                                .frame(width: 8, height: 8)

                            Text(stat.calendarTitle)
                                .font(.caption)
                                .lineLimit(1)

                            Spacer()

                            Text(stat.formattedTime)
                                .font(.caption)
                                .fontWeight(.medium)

                            Text("(\(stat.eventCount))")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.clear)
                        
                        if index < statistics.count - 1 {
                            Divider()
                                .padding(.leading, 8)
                        }
                    }
                }
            }
        }
    }
}
