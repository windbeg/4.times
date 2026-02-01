import SwiftUI

struct CategoryDetailView: View {
    let statistics: [TimeStatistics]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("分类详情")
                .font(.headline)

            if statistics.isEmpty {
                Text("暂无数据")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 20)
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(statistics) { stat in
                        HStack {
                            Circle()
                                .fill(Color(hex: stat.calendarColor))
                                .frame(width: 12, height: 12)

                            Text(stat.calendarTitle)
                                .font(.body)

                            Spacer()

                            Text(stat.formattedTime)
                                .font(.body)
                                .fontWeight(.medium)

                            Text("(\(stat.eventCount))")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.gray.opacity(0.05))
                        .cornerRadius(8)
                    }
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
}
