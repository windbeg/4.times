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
        print("MenuBarViewModel.checkAuthorizationAndLoad: called")
        let status = calendarManager.checkAuthorizationStatus()
        print("MenuBarViewModel.checkAuthorizationAndLoad: status = \(status)")

        switch status {
        case .authorized:
            print("MenuBarViewModel.checkAuthorizationAndLoad: authorized, loading data")
            loadData()
        case .notDetermined:
            print("MenuBarViewModel.checkAuthorizationAndLoad: not determined, requesting authorization")
            requestAuthorization()
        case .denied, .restricted:
            print("MenuBarViewModel.checkAuthorizationAndLoad: denied/restricted, showing error")
            errorMessage = "需要日历访问权限，请在系统设置中授权"
        case .fullAccess, .writeOnly:
            print("MenuBarViewModel.checkAuthorizationAndLoad: fullAccess/writeOnly, loading data")
            loadData()
        @unknown default:
            print("MenuBarViewModel.checkAuthorizationAndLoad: unknown status")
            errorMessage = "未知错误"
        }
    }

    private func requestAuthorization() {
        isLoading = true
        calendarManager.requestAuthorization { [weak self] (granted: Bool, error: Error?) in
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
        print("MenuBarViewModel.loadData: loading data for \(selectedRange.numberOfDays) days")
        isLoading = true

        Task {
            do {
                let events = try calendarManager.fetchEventsForLastNDays(selectedRange.numberOfDays)
                print("MenuBarViewModel.loadData: fetched \(events.count) events")
                cacheManager.saveEvents(events)

                let result = statsCalculator.createStatisticsResult(timeRange: selectedRange, events: events)
                print("MenuBarViewModel.loadData: calculated \(result.statistics.count) statistics groups")

                await MainActor.run {
                    self.statistics = result.statistics
                    self.totalHours = result.totalHours
                    self.isLoading = false
                    self.errorMessage = nil
                    print("MenuBarViewModel.loadData: UI updated")
                }
            } catch {
                print("MenuBarViewModel.loadData: error - \(error.localizedDescription)")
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
        VStack(spacing: 16) {
            Text("TimeTracker")
                .font(.largeTitle)
                .fontWeight(.bold)

            TimeRangeSelector(selectedRange: $viewModel.selectedRange)
                .onChange(of: viewModel.selectedRange) { oldValue, newValue in
                    viewModel.checkAuthorizationAndLoad()
                }

            if viewModel.isLoading {
                ProgressView("加载中...")
                    .frame(maxHeight: .infinity)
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
                .frame(maxHeight: .infinity)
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
                .frame(maxHeight: .infinity)
            } else {
                VStack(spacing: 12) {
                    StatsChartView(statistics: viewModel.statistics)

                    CategoryDetailView(statistics: viewModel.statistics)

                    Spacer()
                }
            }
        }
        .padding()
        .frame(width: 400, height: 500)
        .onAppear {
            viewModel.checkAuthorizationAndLoad()
        }
    }
}
