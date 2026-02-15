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
        case .authorized:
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
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = viewModel.errorMessage {
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle)
                        .foregroundColor(.orange)
                    Text(error)
                        .foregroundColor(.secondary)
                    Button("重试") {
                        viewModel.checkAuthorizationAndLoad()
                    }
                    .buttonStyle(.borderedProminent)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if viewModel.statistics.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "calendar")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                    Text("暂无事件")
                        .foregroundColor(.secondary)
                    Text("请在日历中添加事件后重试")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(spacing: 0) {
                    AppHeader(selectedRange: $viewModel.selectedRange)
                        .onChange(of: viewModel.selectedRange) { _, _ in
                            viewModel.checkAuthorizationAndLoad()
                        }

                    StatsChartView(statistics: viewModel.statistics)

                    CategoryDetailView(statistics: viewModel.statistics)

                    Spacer(minLength: 0)
                }
            }
        }
        .background(Color.systemBackground)
        .cornerRadius(20)
        .shadow(radius: 10)
        .frame(width: 400, height: 550)
        .onAppear {
            viewModel.checkAuthorizationAndLoad()
        }
    }
}

