# AGENTS.md - TimeTracker 项目文档

## 项目概述

**目标**: 开发一款Mac菜单栏日历统计应用，帮助用户追踪和分析时间分配

**核心功能**:
- 从Mac系统日历读取事件数据
- 按日历分组统计时间（工作、个人等）
- 菜单栏快捷访问，支持3天/7天/30天时间范围切换
- 可视化图表展示时间分布

**目标用户**: 编程新手友好，个人使用

## 技术栈

- **语言**: Swift 5.9+
- **UI框架**: SwiftUI
- **日历数据**: EventKit (Apple原生日历框架)
- **图表**: SwiftUI Charts 或 DGCharts
- **最低系统**: macOS 13.0+
- **IDE**: Xcode 15+

## 架构设计

### 核心组件

1. **MenuBarApp**: 主应用，管理菜单栏图标和NSPopover弹窗
2. **CalendarManager**: EventKit封装，读取系统日历事件
3. **StatisticsCalculator**: 时间统计计算引擎
4. **CacheManager**: 数据缓存层，使用UserDefaults或CoreData
5. **Views**: SwiftUI视图组件

### 数据流

```
EventKit → CalendarManager → StatisticsCalculator → UI展示
                     ↓
                CacheManager (本地缓存)
```

### 状态管理

- 使用 `@StateObject` 和 `@Observable` 管理视图状态
- CalendarManager 和 StatisticsManager 作为单例共享
- 数据更新通过 Combine 发布者模式

## 项目结构

```
TimeTracker/
├── App/
│   ├── TimeTrackerApp.swift          # 应用入口
│   └── AppDelegate.swift             # 菜单栏配置和权限请求
├── Managers/
│   ├── CalendarManager.swift         # 日历数据读取 (EventKit)
│   ├── StatisticsCalculator.swift    # 统计计算逻辑
│   └── CacheManager.swift           # 数据缓存管理
├── Models/
│   ├── CalendarEvent.swift           # 事件数据模型
│   ├── TimeStatistics.swift          # 统计数据模型
│   └── CalendarGroup.swift           # 日历分组模型
├── Views/
│   ├── MenuBarView.swift             # 菜单栏弹窗主视图
│   ├── TimeRangeSelector.swift       # 时间范围选择器 (3/7/30天)
│   ├── StatsChartView.swift          # 图表可视化
│   └── CategoryDetailView.swift      # 分类详情视图
├── Utilities/
│   ├── DateExtensions.swift          # 日期处理扩展
│   └── TimeFormatter.swift           # 时间格式化工具
└── Resources/
    ├── Info.plist                    # 权限配置
    └── Assets.xcassets               # 菜单栏图标
```

## 实现步骤

### Phase 1: 基础框架 (第1周)
- [ ] 创建Xcode项目，配置macOS应用模板
- [ ] 实现NSStatusItem菜单栏入口
- [ ] 配置NSPopover弹窗窗口
- [ ] 设置LSUIElement隐藏Dock图标
- [ ] 基础SwiftUI视图搭建

### Phase 2: 日历数据读取 (第2周)
- [ ] 配置EventKit权限 (Info.plist)
- [ ] 实现首次启动权限请求弹窗
- [ ] CalendarManager实现：读取日历列表
- [ ] 读取最近30天的事件数据
- [ ] 处理全天事件和定时事件

### Phase 3: 统计功能 (第3周)
- [ ] 实现按日历分组的时间累计计算
- [ ] TimeRangeSelector: 3天/7天/14天/30天切换
- [ ] 时间格式化: 显示"X小时Y分钟"
- [ ] 处理跨天事件的时间拆分

### Phase 4: 图表可视化 (第4周)
- [ ] 集成SwiftUI Charts或DGCharts
- [ ] 实现饼图展示各日历时间占比
- [ ] 添加图表交互：悬停显示详情
- [ ] 响应时间范围切换时的图表更新

### Phase 5: 数据缓存和优化 (第5周)
- [ ] 首次启动加载30天数据并缓存
- [ ] 后台定时更新机制 (每小时)
- [ ] 性能优化：避免频繁EventKit查询
- [ ] 错误处理：权限拒绝、日历为空等情况

## 关键技术点

### EventKit 权限配置

**Info.plist 添加**:
```xml
<key>NSCalendarsFullUsageDescription</key>
<string>需要访问您的日历数据来统计时间分配</string>
```

**权限请求代码**:
```swift
let store = EKEventStore()
store.requestAccess(to: .event) { granted, error in
    // 处理权限结果
}
```

### 时间计算规则

- **定时事件**: `endDate - startDate`
- **全天事件**: 默认8小时（可配置）
- **跨天事件**: 按天拆分，分别计入各日历
- **并发事件**: 允许重复计算（用户可能同时处理多个事项）

### 菜单栏行为

```swift
let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
let popover = NSPopover()
popover.behavior = .transient  // 外部点击自动关闭
```

### 图表集成方案

**方案A: SwiftUI Charts (推荐)**
- macOS 13+原生支持
- API简洁，声明式语法
- 示例:
```swift
Chart(stats) { item in
    SectorMark(
        angle: .value("时间", item.hours),
        innerRadius: .ratio(0.5),
        angularInset: 2
    )
}
```

**方案B: DGCharts**
- 功能更丰富，支持高级交互
- 需要通过UIViewRepresentable桥接
- 适合复杂图表需求

## 代码风格规范

### Swift 代码约定

**命名**:
- 类名/结构体: 大驼峰 (CalendarManager)
- 变量/函数: 小驼峰 (calculateStats)
- 常量: 小驼峰或全大写 (MAX_DAYS)
- 私有属性: 下划线前缀 (_internalState)

**导入顺序**:
```swift
import SwiftUI
import EventKit
import Charts
```

**类型安全**:
- 优先使用值类型 (struct, enum)
- 使用 `guard let` 和 `if let` 安全解包
- 避免强制解包 (!)
- 使用可选链 (?.)

**错误处理**:
```swift
func loadEvents() throws -> [EKEvent] {
    guard hasPermission else {
        throw CalendarError.permissionDenied
    }
    // ...
}
```

**SwiftUI 视图规范**:
- 使用 `@State` 管理本地状态
- 使用 `@ObservedObject` 管理外部对象
- 避免视图过深，拆分为小组件
- 遵循单一职责原则

### 注释规范

- 复杂逻辑添加行内注释
- 公共API添加文档注释
- 避免无意义的注释

```swift
/// 计算指定时间范围内的统计信息
/// - Parameter days: 天数 (3, 7, 14, 30)
/// - Returns: 分组统计数据
func calculateStats(for days: Int) -> [TimeStatistics]
```

## 构建和测试

### Xcode 配置

- **Minimum Deployment**: macOS 13.0
- **Bundle Identifier**: com.yourname.TimeTracker
- **Team**: Apple Developer ID (用于签名)
- **Build Configuration**: Debug/Release

### 常用命令

**运行应用**:
```bash
# 在Xcode中: Command + R
```

**清理构建**:
```bash
# Xcode菜单: Product > Clean Build Folder
# 或 Command + Shift + K
```

**测试建议**:
1. **空日历测试**: 验证无数据时的UI处理
2. **单日历测试**: 测试基本功能
3. **多日历测试**: 验证分组统计
4. **跨天事件**: 测试事件跨天的时间拆分
5. **大量数据**: 性能压力测试 (100+ 事件)

### 调试技巧

- **打印日志**: 使用 `print()` 或 `os.log`
- **断点**: Xcode断点调试
- **Instruments**: 性能分析和内存泄漏检测
- **EventKit Simulator**: 模拟日历数据

## 开发建议

### 对编程新手

1. **循序渐进**: 按Phase顺序实现，不要急于求成
2. **参考文档**:
   - SwiftUI官方文档
   - EventKit Programming Guide
   - SwiftUI Charts文档
3. **学习资源**:
   - Apple Developer Forums
   - Hacking with Swift
   - Swift by Sundell

### 常见坑点

- **EventKit权限**: 用户拒绝后无法再次请求，需引导用户到系统设置
- **后台更新**: 使用BGAppRefreshTask实现定时更新
- **内存管理**: 避免闭包循环引用 (使用 `[weak self]`)
- **UI线程**: 耗时操作使用Task或DispatchQueue后台执行

## 后续扩展功能 (可选)

- [ ] 数据导出 (CSV, PDF)
- [ ] 自定义工作时长设置
- [ ] 事件手动编辑分类
- [ ] 历史趋势图表
- [ ] iCloud同步
- [ ] 通知提醒: 每日统计摘要

## 相关资源

- **EventKit文档**: https://developer.apple.com/documentation/eventkit
- **SwiftUI文档**: https://developer.apple.com/documentation/swiftui
- **SwiftUI Charts**: https://developer.apple.com/documentation/charts
- **macOS App编程指南**: https://developer.apple.com/library/archive/documentation/MacOSX/Conceptual/BPSystemStartup/Chapters/SettingUpLoginItems.html

---

**最后更新**: 2026-01-30
**项目状态**: 规划阶段
