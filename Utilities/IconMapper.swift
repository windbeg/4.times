import SwiftUI

struct IconMapper {
    static let iconMapping: [String: String] = [
        "工作": "💼",
        "Work": "💼",
        "job": "💼",

        "法定节假日": "📅",
        "Holiday": "📅",
        "holiday": "📅",

        "个人生活": "👤",
        "Personal": "👤",
        "personal": "👤",

        "读书学习": "📚",
        "Study": "📚",
        "Learning": "📚",

        "放松": "🍃",
        "Relax": "🍃",
        "Leisure": "🍃",

        "运动": "🏃",
        "Exercise": "🏃",

        "健康": "❤️",
        "Health": "❤️",

        "娱乐": "🎮",
        "Entertainment": "🎮",

        "购物": "🛒",
        "Shopping": "🛒",

        "家庭": "🏠",
        "Family": "🏠",

        "朋友": "👥",
        "Friends": "👥",

        "会议": "📝",
        "Meeting": "📝",

        "项目": "📊",
        "Project": "📊",

        "其他": "📌",
        "Other": "📌"
    ]

    static func icon(for calendarTitle: String) -> String {
        for (key, icon) in iconMapping {
            if calendarTitle.localizedCaseInsensitiveContains(key) {
                return icon
            }
        }
        return "📌"
    }

    static func color(for calendarTitle: String) -> Color {
        let colorMapping: [String: Color] = [
            "工作": .morandiIndigo,
            "Work": .morandiIndigo,

            "法定节假日": .morandiTeal,
            "Holiday": .morandiTeal,

            "个人生活": .morandiOrange,
            "Personal": .morandiOrange,

            "读书学习": .morandiMint,
            "Study": .morandiMint,

            "放松": .morandiGray,
            "Relax": .morandiGray
        ]

        for (key, color) in colorMapping {
            if calendarTitle.localizedCaseInsensitiveContains(key) {
                return color
            }
        }

        let morandiColors: [Color] = [
            .morandiIndigo,
            .morandiTeal,
            .morandiOrange,
            .morandiMint,
            .morandiGray
        ]

        let hash = abs(calendarTitle.hashValue)
        return morandiColors[hash % morandiColors.count]
    }
}