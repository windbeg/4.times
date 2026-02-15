import SwiftUI
import Charts

struct StatsChartView: View {
    let statistics: [TimeStatistics]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if statistics.isEmpty {
                Text("暂无数据")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 200)
            } else {
                ZStack {
                    Chart(statistics) { stat in
                        SectorMark(
                            angle: .value("时间", stat.totalHours),
                            innerRadius: .ratio(0.55),
                            angularInset: 4
                        )
                        .foregroundStyle(colorForStat(stat))
                        .cornerRadius(8)
                        .opacity(stat.totalHours > 0 ? 1 : 0)
                    }
                    .chartAngleSelection(value: .constant(nil))
                    .overlay(alignment: .center) {
                        let totalHours = statistics.reduce(0) { $0 + $1.totalHours }
                        VStack(spacing: 4) {
                            Text("\(Int(totalHours))h")
                                .font(.system(size: 36))
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                                .transition(.scale.combined(with: .opacity))
                            Text("总计")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                                .transition(.opacity)
                        }
                    }
                    .frame(height: 200)
                    .padding(.horizontal, 24)
                }
            }
        }
        .padding(.top, 32)
        .padding(.bottom, 32)
    }

    private func colorForStat(_ stat: TimeStatistics) -> Color {
        let morandiColors: [Color] = [
            .morandiIndigo,
            .morandiTeal,
            .morandiOrange,
            .morandiMint,
            .morandiGray
        ]

        let hash = abs(stat.calendarTitle.hashValue)
        return morandiColors[hash % morandiColors.count]
    }
}
