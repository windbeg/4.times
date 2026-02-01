#!/bin/bash

echo "=== TimeTracker 权限修复验证 ==="
echo ""

echo "1. 检查应用进程..."
if pgrep -x "TimeTracker" > /dev/null; then
    echo "   ✅ TimeTracker 正在运行"
else
    echo "   ❌ TimeTracker 未运行"
    echo "   正在启动应用..."
    open TimeTracker.app
    sleep 3
fi

echo ""
echo "2. 检查权限状态..."
SWIFT_CODE=$(cat <<'EOF'
import Foundation
import EventKit

let store = EKEventStore()
let status = EKEventStore.authorizationStatus(for: .event)
let isAuthorized = (status == .authorized || status == .fullAccess || status == .writeOnly)

print("\(isAuthorized)")
EOF
)

AUTHORIZED=$(swift <<< "$SWIFT_CODE" 2>/dev/null | tail -1)

if [ "$AUTHORIZED" = "true" ]; then
    echo "   ✅ 权限已授权"
else
    echo "   ❌ 权限未授权"
    echo ""
    echo "   解决方法:"
    echo "   1. 打开 '系统设置' > '隐私与安全性' > '日历'"
    echo "   2. 找到 TimeTracker 并确保已勾选"
    echo "   3. 重启应用"
fi

echo ""
echo "3. 验证数据读取..."
if [ "$AUTHORIZED" = "true" ]; then
    SWIFT_TEST=$(cat <<'EOF'
import Foundation
import EventKit

let store = EKEventStore()
let calendars = store.calendars(for: .event)
let endDate = Date()
let startDate = Calendar.current.date(byAdding: .day, value: -7, to: endDate)!
let predicate = store.predicateForEvents(withStart: startDate, end: endDate, calendars: calendars)
let events = store.events(matching: predicate)

print("\(calendars.count),\(events.count)")
EOF
)
    
    RESULT=$(swift <<< "$SWIFT_TEST" 2>/dev/null | tail -1)
    CALENDARS=$(echo $RESULT | cut -d',' -f1)
    EVENTS=$(echo $RESULT | cut -d',' -f2)
    
    echo "   日历数量: $CALENDARS"
    echo "   事件数量: $EVENTS"
    
    if [ "$CALENDARS" -gt 0 ] && [ "$EVENTS" -gt 0 ]; then
        echo "   ✅ 数据读取成功"
    else
        echo "   ⚠️  数据读取失败或没有数据"
    fi
else
    echo "   跳过（权限未授权）"
fi

echo ""
echo "4. 应用状态..."
echo "   进程ID: $(pgrep -x TimeTracker | head -1)"
echo "   应用路径: TimeTracker.app"
echo "   构建时间: $(date +"%Y-%m-%d %H:%M:%S")"

echo ""
echo "=== 验证完成 ==="
echo ""
echo "用户操作指南:"
echo "1. 点击菜单栏中的日历图标"
echo "2. 查看是否显示统计数据或错误信息"
echo "3. 如果显示'权限被拒绝'，请检查系统设置"
echo "4. 如果显示统计数据，说明修复成功！"
echo ""
echo "详细修复报告: PERMISSION_FIX_REPORT.md"
