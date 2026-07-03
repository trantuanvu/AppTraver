



import Foundation
import SwiftUI

@MainActor
final class MyBookingsViewModel: ObservableObject {

    // Filter UI
    @Published var selectedStatus: BookingStatus = .processing
    @Published var fromDate: Date? = nil
    @Published var toDate: Date? = nil
    @Published var keyword: String = ""

    // Data
    @Published private(set) var items: [MyBookingCardItem] = []
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var isLoadingMore: Bool = false
    @Published private(set) var errorMessage: String?

    private var currentPage: Int = 0
    private var totalPages: Int = 1
    private let pageSize: Int = 20

    private let fetchUseCase: FetchMyBookingsUseCase

    init(fetchUseCase: FetchMyBookingsUseCase = FetchMyBookingsUseCase()) {
        self.fetchUseCase = fetchUseCase
    }

    // MARK: - Build filter cho API
    private func currentFilter(page: Int) -> MyBookingsFilter {  // ✅ NEW
        let calendar = Calendar.current
        let from = fromDate != nil ? calendar.startOfDay(for: fromDate!) : nil
        let to = toDate != nil ? calendar.date(bySettingHour: 23, minute: 59, second: 59, of: toDate!) : nil

        return MyBookingsFilter(
            status: selectedStatus,
            fromDate: from,
            toDate: to,
            keyword: keyword.isEmpty ? nil : keyword,
            page: page,
            pageSize: pageSize
        )
    }

    // MARK: - Reload / Refresh
    func reload() async {                                    // ✅ FULL reload
        guard !isLoading else { return }
        currentPage = 0
        totalPages = 1
        items.removeAll()
        await loadPage(filter: currentFilter(page: 0), reset: true)
    }

//    func reloadFromPull() async {                             // ✅ Pull-to-refresh
//        guard !isLoading, !isLoadingMore else { return }
//        currentPage = 0
//        totalPages = 1
//        items.removeAll()
//        await loadPage(filter: currentFilter(page: 0), reset: true)
//    }
    
    func reloadFromPull(status: BookingStatus? = nil) async {
        guard !isLoading, !isLoadingMore else { return }

        // 🔥 Nếu có status mới từ TabView, cập nhật trước
        if let status = status { selectedStatus = status }

        currentPage = 0
        totalPages = 1
        items.removeAll()

        // 🔥 Build filter mới theo status + fromDate/toDate/keyword
        await loadPage(filter: currentFilter(page: 0), reset: true)
    }

    // MARK: - Load more
    func loadMoreIfNeeded(currentItem: MyBookingCardItem?) async {   // ✅ async + filter đúng page
        guard let currentItem = currentItem else { return }
        guard currentItem.id == items.last?.id else { return }
        guard !isLoading, !isLoadingMore else { return }
        guard currentPage + 1 < totalPages else { return }

        let nextPage = currentPage + 1
        await loadPage(filter: currentFilter(page: nextPage), reset: false)
    }

    // MARK: - Apply filter / status
    func applyFilter(status: BookingStatus? = nil) {                // ✅ chọn status mới reload
        if let status = status { selectedStatus = status }
        Task { await reload() }  // reload page 0 + filter hiện tại
    }

    // MARK: - Load page
    private func loadPage(filter: MyBookingsFilter, reset: Bool) async {   // ✅ tách loadPage nhận filter
        if reset { isLoading = true; errorMessage = nil }
        else { isLoadingMore = true }

        do {
            let envelope = try await fetchUseCase.execute(filter: filter)
            let pageInfo = envelope.data.page
            totalPages = pageInfo.totalPages
            currentPage = pageInfo.page

            let mapped = envelope.data.bookings.map(MyBookingUIMapper.map)

            if reset {
                items = mapped
            } else {
                let newItems = mapped.filter { newItem in
                    !items.contains(where: { $0.id == newItem.id })
                }
                items.append(contentsOf: newItems)
            }

        } catch {
            errorMessage = error.localizedDescription
            print("❌ MyBookings decode error:", error)
        }

        isLoading = false
        isLoadingMore = false
    }

    // MARK: - Helpers cho View
    var bookings: [MyBookingCardItem] { items }
    var showEmptyState: Bool { !isLoading && items.isEmpty }
    var canLoadMore: Bool { currentPage + 1 < totalPages }

    func initialLoad() async {                    // ✅ lần đầu vào màn hình
        guard items.isEmpty else { return }
        await reload()
    }

    func onTapSearch() { Task { await reload() } }
    func onChangeStatus(_ status: BookingStatus?) { applyFilter(status: status) }
    func loadMore() async { await loadMoreIfNeeded(currentItem: items.last) }
}
