import SwiftUI

struct IconMapper {
    static let iconMapping: [String: String] = [
        "工作": "briefcase.fill",
        "Work": "briefcase.fill",
        "job": "briefcase.fill",
        "办公": "briefcase.fill",

        "法定节假日": "calendar.badge.clock",
        "Holiday": "calendar.badge.clock",
        "holiday": "calendar.badge.clock",
        "假期": "calendar.badge.clock",

        "个人生活": "person.fill",
        "Personal": "person.fill",
        "personal": "person.fill",
        "生活": "person.fill",

        "读书学习": "book.fill",
        "Study": "book.fill",
        "Learning": "book.fill",
        "学习": "book.fill",

        "放松": "leaf.fill",
        "Relax": "leaf.fill",
        "Leisure": "leaf.fill",
        "休闲": "leaf.fill",

        "运动": "figure.run",
        "Exercise": "figure.run",
        "健身": "figure.run",

        "健康": "heart.fill",
        "Health": "heart.fill",
        "医疗": "heart.fill",

        "娱乐": "gamecontroller.fill",
        "Entertainment": "gamecontroller.fill",
        "游戏": "gamecontroller.fill",

        "购物": "cart.fill",
        "Shopping": "cart.fill",
        "买东西": "cart.fill",

        "家庭": "house.fill",
        "Family": "house.fill",
        "Home": "house.fill",

        "朋友": "person.2.fill",
        "Friends": "person.2.fill",
        "聚会": "person.2.fill",

        "会议": "clipboard.fill",
        "Meeting": "clipboard.fill",

        "项目": "chart.bar.fill",
        "Project": "chart.bar.fill",

        "开发": "laptopcomputer",
        "Development": "laptopcomputer",
        "Programming": "laptopcomputer",

        "设计": "paintbrush.fill",
        "Design": "paintbrush.fill",

        "文档": "doc.text.fill",
        "Documentation": "doc.text.fill",

        "通话": "phone.fill",
        "Call": "phone.fill",

        "旅行": "airplane",
        "Travel": "airplane",

        "餐饮": "fork.knife",
        "Dining": "fork.knife",

        "睡眠": "bed.double.fill",
        "Sleep": "bed.double.fill",

        "其他": "tag.fill",
        "Other": "tag.fill"
    ]

    static func icon(for calendarTitle: String) -> String {
        for (key, icon) in iconMapping {
            if calendarTitle.localizedCaseInsensitiveContains(key) {
                return icon
            }
        }
        return "tag.fill"
    }

    static func color(for calendarTitle: String) -> Color {
        let colorMapping: [String: Color] = [
            "工作": .morandiIndigo,
            "Work": .morandiIndigo,
            "开发": .morandiIndigo,

            "法定节假日": .morandiTeal,
            "Holiday": .morandiTeal,

            "个人生活": .morandiOrange,
            "Personal": .morandiOrange,

            "读书学习": .morandiMint,
            "Study": .morandiMint,

            "放松": .morandiGray,
            "Relax": .morandiGray,

            "运动": .morandiTeal,
            "Exercise": .morandiTeal,

            "健康": .morandiOrange,
            "Health": .morandiOrange,

            "娱乐": .morandiIndigo,
            "Entertainment": .morandiIndigo,

            "购物": .morandiMint,
            "Shopping": .morandiMint,

            "家庭": .morandiOrange,
            "Family": .morandiOrange,

            "朋友": .morandiTeal,
            "Friends": .morandiTeal,

            "会议": .morandiIndigo,
            "Meeting": .morandiIndigo,

            "项目": .morandiMint,
            "Project": .morandiMint,

            "设计": .morandiIndigo,
            "Design": .morandiIndigo,

            "文档": .morandiGray,
            "Documentation": .morandiGray,

            "旅行": .morandiTeal,
            "Travel": .morandiTeal,

            "餐饮": .morandiOrange,
            "Dining": .morandiOrange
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