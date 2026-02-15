import SwiftUI

@Observable
class MenuBarViewModel {
    var isLoading = false
    var selectedRange: TimeRange = .sevenDays
    var statistics: [TimeStatistics] = []
    var totalHours: Double = 0
    var errorMessage: String?

    private let calendarManager = CalendarManager.shared
    private let statsCalculator = StatisticsCalculator()
    private let cacheManager = CacheManager.shared

    func checkAuthorizationAndLoad() {
        let status = calendarManager.checkAuthorizationStatus()

        switch status {
        case .authorized, .fullAccess, .writeOnly:
            loadData()
        case .notDetermined:
            requestAuthorization()
        case .denied, .restricted:
            errorMessage = "需要日历访问权限，请在系统设置中授权"
        @unknown default:
            errorMessage = "未知错误"
        }
    }

    private func requestAuthorization() {
        isLoading = true
        calendarManager.requestAuthorization { [weak self] granted, error in
            guard let self = self else { return }
            DispatchQueue.main.async {
                self.isLoading = false
                if granted {
                    self.loadData()
                } else {
                    self.errorMessage = "权限被拒绝"
                }
            }
        }
    }

    private func loadData() {
        isLoading = true

        Task {
            do {
                let events = try calendarManager.fetchEventsForLastNDays(selectedRange.numberOfDays)
                cacheManager.saveEvents(events)

                let result = statsCalculator.createStatisticsResult(timeRange: selectedRange, events: events)

                await MainActor.run {
                    self.statistics = result.statistics
                    self.totalHours = result.totalHours
                    self.isLoading = false
                    self.errorMessage = nil
                }
            } catch {
                await MainActor.run {
                    self.isLoading = false
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
}

struct MenuBarView: View {
    @State private var viewModel = MenuBarViewModel()

    var body: some View {
        VStack(spacing: 0) {
            if viewModel.isLoading {
                ProgressView("加载中...")
                    .font(.system(size: 11))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = viewModel.errorMessage {
                VStack(spacing: 11) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 32))
                        .foregroundColor(.orange)
                    Text(error)
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    Button("重试") {
                        viewModel.checkAuthorizationAndLoad()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(21)
            } else if viewModel.statistics.isEmpty {
                VStack(spacing: 11) {
                    Image(systemName: "calendar")
                        .font(.system(size: 37))
                        .foregroundColor(.morandiGray.opacity(0.6))
                    Text("暂无事件")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                    Text("请在日历中添加事件后重试")
                        .font(.system(size: 9))
                        .foregroundColor(.secondary.opacity(0.8))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(21)
            } else {
                VStack(spacing: 0) {
                    AppHeader(selectedRange: $viewModel.selectedRange)
                        .onChange(of: viewModel.selectedRange) { _, _ in
                            viewModel.checkAuthorizationAndLoad()
                        }
                    
                    ScrollView(.vertical, showsIndicators: true) {
                        VStack(spacing: 0) {
                            StatsChartView(statistics: viewModel.statistics)

                            CategoryDetailView(statistics: viewModel.statistics)
                                .padding(.bottom, 20)
                        }
                    }
                }
            }
        }
        .background(Color.systemBackground)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.08), radius: 16, x: 0, y: 8)
        .frame(width: 320, height: 480)
        .onAppear {
            viewModel.checkAuthorizationAndLoad()
        }
    }
}

struct AppHeader: View {
    @Binding var selectedRange: TimeRange

    var body: some View {
        VStack(spacing: 24) {
            ZStack {
                Text("TimeTracker")
                    .font(.system(size: 24, weight: .bold, design: .default))
                    .foregroundColor(.primary)
                    .tracking(0.5)
                
                HStack {
                    Spacer()
                    Button(action: {
                        NSApplication.shared.terminate(nil)
                    }) {
                        Text("退出")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.secondary.opacity(0.1))
                            .cornerRadius(12)
                    }
                    .buttonStyle(.plain)
                }
            }

            TimeRangeSelector(selectedRange: $selectedRange)
        }
        .padding(.top, 32)
        .padding(.horizontal, 24)
        .padding(.bottom, 16)
    }
}

