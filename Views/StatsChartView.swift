import SwiftUI
import Charts

struct StatsChartView: View {
    let statistics: [TimeStatistics]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("时间分布")
                .font(.subheadline)

            if statistics.isEmpty {
                Text("暂无数据")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 150)
            } else {
                ZStack {
                    Chart(statistics) { stat in
                        SectorMark(
                            angle: .value("时间", stat.totalHours),
                            innerRadius: .ratio(0.5),
                            angularInset: 2
                        )
                        .foregroundStyle(colorForStat(stat))
                    }
                    .chartForegroundOverlay { proxy in
                        GeometryReader { geometry in
                            ForEach(statistics) { stat in
                                if stat.totalHours > 0.5 {
                                    let totalHours = statistics.reduce(0) { $0 + $1.totalHours }
                                    let angle = calculateAngle(for: stat, in: statistics, total: totalHours)
                                    let position = calculatePosition(angle: angle, in: geometry.size)
                                    
                                    Text("\(Int(stat.totalHours))h")
                                        .font(.caption2)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                        .position(x: position.x, y: position.y)
                                }
                            }
                        }
                    }
                    .overlay(alignment: .center) {
                        let totalHours = statistics.reduce(0) { $0 + $1.totalHours }
                        VStack(spacing: 2) {
                            Text("总计")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                            Text("\(Int(totalHours))h")
                                .font(.headline)
                                .fontWeight(.bold)
                        }
                    }
                    .frame(height: 150)
                }
            }
        }
    }

    private func colorForStat(_ stat: TimeStatistics) -> Color {
        if let hexColor = Color(hex: stat.calendarColor) {
            return hexColor
        }
        return Color.blue
    }

    private func calculateAngle(for stat: TimeStatistics, in statistics: [TimeStatistics], total: Double) -> Double {
        var accumulatedHours: Double = 0
        for s in statistics {
            if s.calendarTitle == stat.calendarTitle {
                break
            }
            accumulatedHours += s.totalHours
        }
        
        let startAngle = (accumulatedHours / total) * 360
        let endAngle = ((accumulatedHours + stat.totalHours) / total) * 360
        let midAngle = (startAngle + endAngle) / 2
        
        return midAngle
    }

    private func calculatePosition(angle: Double, in size: CGSize) -> CGPoint {
        let radius = min(size.width, size.height) / 2 * 0.75
        let radians = angle * .pi / 180
        
        let x = size.width / 2 + radius * cos(radians)
        let y = size.height / 2 + radius * sin(radians)
        
        return CGPoint(x: x, y: y)
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
