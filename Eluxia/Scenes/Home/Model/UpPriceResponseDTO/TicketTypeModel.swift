import Foundation

struct TicketTypeModel: Identifiable, Hashable {
    let id: String
    let title: String
    let pricePerPax: Double
    let currency: String
    let cabinBaggage: String
    let cabinName: String
    let checkedBaggage: String
    let reschedulable: Bool
    let refundable: Bool
    let flightId: String?  // ID từ API backend (ví dụ /flight/search)
    let iconLink: String?  // Logo của hãng hàng không
    
    // Thêm thông tin thời gian và thành phố, có thể có giá trị nil
    let departDateText: String?  // Thời gian khởi hành
    let departTimeText: String?  // Thời gian khởi hành (giờ)
    let arriveDateText: String?  // Thời gian đến
    let arriveTimeText: String?  // Thời gian đến (giờ)
    let departCity: String?  // Thành phố khởi hành
    let departCode: String?  // Mã sân bay khởi hành
    let arriveCity: String?  // Thành phố đến
    let arriveCode: String?  // Mã sân bay đến
    let stops: String?           // Số lần dừng
    let stopDurationText: String?  // Thời gian dừng
    let avgPriceText: String?  // Giá trung bình
    let totalPrice: Double?  // Tổng giá
    let totalPax: Int?  // ✅ NEW: lấy từ totalPax của API
    
}
