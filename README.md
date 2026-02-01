# TimeTracker - Mac日历时间统计应用

一款Mac菜单栏日历统计应用，帮助您追踪和分析时间分配。

## 功能特性

- ✅ 从Mac系统日历读取事件数据
- ✅ 按日历分组统计时间（工作、个人等）
- ✅ 菜单栏快捷访问
- ✅ 支持3天/7天/14天/30天时间范围切换
- ✅ 可视化饼图展示时间分布
- ✅ 数据缓存，提升性能

## 系统要求

- macOS 14.0+
- Swift 5.9+ 和 Swift Package Manager
- 或 Xcode 15+（可选）

## 如何构建

### 方案A: 使用 Swift Package Manager（推荐，无需Xcode）

1. **使用便捷脚本一键构建和运行**：

```bash
./run.sh
```

或者手动构建：

```bash
./build.sh        # 构建应用
open TimeTracker.app   # 运行应用
```

2. **手动构建步骤**：

```bash
# 构建可执行文件
swift build

# 创建.app bundle结构
mkdir -p TimeTracker.app/Contents/MacOS
mkdir -p TimeTracker.app/Contents/Resources

# 复制文件
cp .build/debug/TimeTracker TimeTracker.app/Contents/MacOS/
cp Resources/Info.plist TimeTracker.app/Contents/

# 代码签名
codesign --force --deep --sign - TimeTracker.app

# 运行应用
open TimeTracker.app
```

### 方案B: 使用 Xcode（可选）

如果您有 Xcode，可以创建 Xcode 项目：

1. 打开 Xcode
2. 选择 "File" > "New" > "Project"
3. 选择 "macOS" > "App"
4. 输入项目名称: `TimeTracker`
5. 选择 Interface: `SwiftUI`
6. 选择 Language: `Swift`
7. 将 `Sources/TimeTracker/` 下的所有Swift文件和 `Resources/Info.plist` 添加到项目
8. 配置项目的 Info.plist 添加权限描述（见下文）
9. 按 `Command + R` 运行

### 配置 Info.plist

`Resources/Info.plist` 中已配置以下必需的键值：

**Required Keys**:
- `NSCalendarsFullUsageDescription` (String): 需要访问您的日历数据来统计时间分配
- `LSUIElement` (Boolean): `true` (隐藏Dock图标)
- `CFBundleExecutable` (String): `TimeTracker`

### 构建产物

构建完成后，将在项目根目录生成 `TimeTracker.app`。

## 项目结构

```
TimeTracker/
├── Package.swift            # Swift Package Manager 配置
├── build.sh                # 构建脚本
├── run.sh                  # 运行脚本
├── Sources/
│   └── TimeTracker/        # Swift源代码
│       ├── TimeTrackerApp.swift
│       ├── AppDelegate.swift
│       ├── MenuBarView.swift
│       ├── TimeRangeSelector.swift
│       ├── StatsChartView.swift
│       ├── CategoryDetailView.swift
│       ├── CalendarEvent.swift
│       ├── TimeStatistics.swift
│       ├── CalendarManager.swift
│       ├── StatisticsCalculator.swift
│       ├── CacheManager.swift
│       ├── DateExtensions.swift
│       └── TimeFormatter.swift
├── Resources/
│   └── Info.plist         # 应用配置和权限
├── App/                   # 原始源文件（已移动到Sources）
├── Views/                 # 原始源文件（已移动到Sources）
├── Models/                # 原始源文件（已移动到Sources）
├── Managers/              # 原始源文件（已移动到Sources）
├── Utilities/             # 原始源文件（已移动到Sources）
├── README.md
├── AGENTS.md
└── TimeTracker.app        # 构建产物
```

## 使用说明

### 首次启动

1. 点击菜单栏中的日历图标
2. 系统会请求日历访问权限，点击"允许"
3. 应用会自动加载最近7天的日历数据

### 功能说明

- **时间范围切换**: 点击3天/7天/14天/30天按钮查看不同时间段的数据
- **图表查看**: 饼图展示各日历的时间占比
- **分类详情**: 查看每个日历的详细统计和事件数量

### 数据来源

应用读取Mac系统日历中的所有事件，按事件所在的日历进行分组统计。

## 开发说明

详见 `AGENTS.md` 文件，包含：
- 技术栈和架构设计
- 实现步骤
- 代码风格规范
- 测试和调试指南

## 常见问题

### Q: 为什么无法加载日历数据？

A: 请确保已在"系统设置" > "隐私与安全性" > "日历"中授权TimeTracker访问权限。

### Q: 如何调整全天事件的工时？

A: 目前全天事件默认计算为8小时，可在 `Sources/TimeTracker/CalendarEvent.swift` 中修改 `duration` 属性的计算逻辑。

### Q: 支持哪些macOS版本？

A: macOS 14.0及以上版本（因为使用了@Observable宏和SwiftUI Charts的某些API）。

### Q: 如何修改代码后重新构建？

A: 运行 `./build.sh` 重新构建，或 `./run.sh` 重新构建并运行。

### Q: 构建失败怎么办？

A:
1. 确认 Swift 版本: `swift --version` (需要5.9+)
2. 确认 macOS 版本: `sw_vers` (需要14.0+)
3. 清理构建缓存: `rm -rf .build && swift build`

### Q: 如何调试应用？

A:
1. 在终端中运行可执行文件: `./.build/debug/TimeTracker`
2. 查看 Console.app 中的日志
3. 在代码中添加 `print()` 语句进行调试

## 未来计划

- [ ] 数据导出功能（CSV、PDF）
- [ ] 自定义工作时长设置
- [ ] 历史趋势图表
- [ ] iCloud数据同步
- [ ] 每日统计摘要通知

## 许可证

本项目仅供个人学习和使用。

---

**最后更新**: 2026-01-30
