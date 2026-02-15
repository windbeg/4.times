import SwiftUI
import Charts

struct StatsChartView: View {
    let statistics: [TimeStatistics]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if statistics.isEmpty {
                Text("暂无数据")
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 147)
            } else {
                ZStack {
                    Chart(statistics) { stat in
                        SectorMark(
                            angle: .value("时间", stat.totalHours),
                            innerRadius: .ratio(0.65),
                            angularInset: 1
                        )
                        .foregroundStyle(colorForStat(stat))
                        .opacity(stat.totalHours > 0 ? 1 : 0)
                    }
                    .chartAngleSelection(value: Binding.constant(nil as Double?))
                    .chartLegend(.hidden)
                    .overlay(alignment: .center) {
                        let totalHours = statistics.reduce(0) { $0 + $1.totalHours }
                        VStack(spacing: 2) {
                            Text("\(Int(totalHours))h")
                                .font(.system(size: 40, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)
                                .transition(.scale.combined(with: .opacity))
                            Text("总计")
                                .font(.system(size: 12, weight: .regular))
                                .foregroundColor(.secondary)
                                .transition(.opacity)
                        }
                    }
                    .frame(height: 220)
                    .padding(.horizontal, 32)
                }
            }
        }
        .padding(.top, 8)
        .padding(.bottom, 24)
    }

    private func colorForStat(_ stat: TimeStatistics) -> Color {
        let colors: [Color] = [
            .modernBlue,
            .modernTeal,
            .modernGreen,
            .modernOrange,
            .modernGray
        ]

        let hash = abs(stat.calendarTitle.hashValue)
        return colors[hash % colors.count]
    }
}
