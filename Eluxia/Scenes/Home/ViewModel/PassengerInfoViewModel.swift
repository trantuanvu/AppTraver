

// PassengerInfoViewModel.swift

import Foundation
import SwiftUI
import Combine
import SwiftData

enum SheetContext {
    case contact
    case passenger
}

enum PriceRecalcSource {
    case baggage
    case meal
    case general
}

// Giữ nguyên enum cũ
enum PassengerSheet: Identifiable, Equatable {
    case none, contactInfo, passengerInfo, passengerHistoryList,  extraBaggage, seatSelection, mealSelection, titlePicker, areaCodePicker, dobPicker, expiryPicker, nationalityPicker, countryOfIssuePicker
    var id: String {
        switch self {
        case .none: return "none"
        case .contactInfo: return "contactInfo"
        case .passengerInfo: return "passengerInfo"
        case .passengerHistoryList: return "passengerHistoryList"
        case .extraBaggage: return "extraBaggage"
        case .seatSelection: return "seatSelection"
        case .mealSelection: return "mealSelection"
        case .titlePicker: return "titlePicker"
        case .areaCodePicker: return "areaCodePicker"
        case .dobPicker: return "dobPicker"
        case .expiryPicker: return "expiryPicker"
        case .nationalityPicker: return "nationalityPicker"
        case .countryOfIssuePicker: return "countryOfIssuePicker"
        }
    }
}

enum BookingCreateState: Equatable {
    case idle, loading
    case success(BookingCreateData)
    case error(String)
}

final class PassengerInfoViewModel: ObservableObject {
    
   
    // State HistoryContact
    @Published var contactHistory: [ContactHistoryItem] = []
    @Published var showContactHistory: Bool = false
    @Published var isLoadingContactHistory: Bool = false
    private let contactHistoryUseCase = ContactHistoryUseCase()
    private var hasLoadedContactHistory = false
    
    //STATE HISTORY PASSENGER
    // MARK: - Passenger History
    @Published var passengerHistory: [PassengerHistoryItem] = []
    @Published var isLoadingPassengerHistory: Bool = false
    @Published var hasLoadedPassengerHistory: Bool = false
    @Published var showPassengerHistory: Bool = false
    @Published var hasInteractedWithPassengerFirstName: Bool = false
    @Published var isSelectingPassengerFromDropdown: Bool = false
    @Published var showPassengerHistoryList = false
    private let passengerHistoryUseCase = PassengerHistoryUseCase()
    //
    // STATE CALL API GET INFO USER LOGIN
    private let userProfileUseCase = UserProfileUseCase()
    private var hasLoadedUserProfile = false
    
    @Published var shouldDestroyPaymentWebView = false
    //
    var hasServerPassengers: Bool {
        !passengers.isEmpty
    }
    /// Lưu path trước khi đi login để back đúng
    @Published var pathBeforeLogin: [BookingRoute] = []
    
    @Published var hasInitialBooking: Bool = false
    @Published var isContactExpanded: Bool = false
   
    @Published var departHasBaggage: Bool = false
    @Published var returnHasBaggage: Bool = false
    
    @Published var departHasMeal: Bool = false
    @Published var returnHasMeal: Bool = false
    
    @Published var lastPaymentTokenId: String = ""
    
    
    // MARK: - UI card support (OR logic)
    var hasBaggageExtraService: Bool {
        departHasBaggage || returnHasBaggage
    }
    
    var hasMealExtraService: Bool {
        departHasMeal || returnHasMeal
    }
    
    //EXTRA SERVICE
    var departFlightId: String?
    var returnFlightId: String?
    var isRoundTrip: Bool {
        return departFlightId != nil && returnFlightId != nil
    }
    
    enum ExtraServiceType: String {
        case meal = "Meal"
        case baggage = "Baggage"
    }
    
    private func segmentId(for leg: TripLeg) -> String? {
        switch leg {
        case .depart:
            return departFlightId
        case .return:
            return returnFlightId ?? departFlightId
        }
    }
    
    // ====== Contact / UI flags (giữ nguyên) ======
    @Published var showContactSheet: Bool = false
    @Published var showLogin: Bool = false
    @Published var isPriceExpanded: Bool = false
    
    // ====== Fare models (giữ nguyên) ======
    @Published var adultPrice: PriceDetailModel
    @Published var childPrice: PriceDetailModel
    @Published var infantPrice: PriceDetailModel
    
    // ====== Add-ons (giữ nguyên) ======
    @Published var addOns: [AddOnModel]
    @Published var serviceFee: Double = 10.50
    @Published var currencyCode: String = "USD"
    
    // ====== Sheets (giữ nguyên) ======
    @Published var showExtraBaggageSheet: Bool = false
    @Published var showSeatSelectionSheet: Bool = false
    @Published var showMealSelectionSheet: Bool = false
    @Published var activeSheet: PassengerSheet = .none
    @Published var sheetContext: SheetContext = .passenger
    
    // ====== Contact model (giữ nguyên) ======
    @Published var model: ContactInfoModel
    @Published var passengerModel: ContactInfoModel = ContactInfoModel()
    
    // ====== Area codes local (giữ nguyên) ======
    @Published var areaCodes: [AreaCode] = []
    @Published var selectedAreaCode: AreaCode? = nil
    
    // ====== Login / Contact state (giữ nguyên) ======
    @Published var isLoggedIn: Bool = false
    @Published var userName: String? = nil
    @Published var userAvatarName: String = "avatar"
    @Published var isContactSaved: Bool = false
    
    // ====== Error gates (giữ nguyên, tách 2 form) ======
    @Published var shouldShowContactErrors: Bool = false
    @Published var shouldShowPassengerErrors: Bool = false
    
    // ====== Passenger fields (giữ nguyên) ======
    @Published var dob: String = ""                // dd/MM/yyyy
    @Published var nationality: String = ""
    @Published var idOrPassport: String = ""
    @Published var passportNumber: String = ""
    @Published var countryOfIssue: String = ""
    @Published var expiryDate: String = ""         // dd/MM/yyyy
    
    // ====== (MỚI) Kết quả quốc gia từ API ======
    // Dùng cho Nationality/CountryOfIssue + map ra area code khi cần
    @Published var countryResults: [Country] = [] {
        didSet {
            // Ưu tiên area codes từ API nếu có dialCode
            self.areaCodesFromAPI = Self.uniqueAreaCodes(from: countryResults)
            
        }
    }
    
    // ====== (MỚI) Area code map từ countryResults ======
    @Published var areaCodesFromAPI: [AreaCode] = []
    @Published var departureDate: Date? = nil  // ⬅️ ngày khởi hành lấy từ SelectFlight/Booking
    @Published var returnDate: Date? = nil
    @Published var isRoundTripBooking: Bool = false

  
    private var cancellables = Set<AnyCancellable>()
    
    // ====== (MỚI) Debounce / inflight task cho search ======
    private var countrySearchDebounceTask: Task<Void, Never>? = nil
    private var countryInflightTask: Task<[Country], Error>? = nil
    
    // ...
    @Published var passengers: [PassengerSlot: PassengerEntry] = [:]
    @Published var editingSlot: PassengerSlot? = nil
    
    //CREATED BOOKING
    @Published var bookingId: String? = nil // Lưu bookingId sau khi tạo booking
    @Published var bookingState: BookingCreateState = .idle
    @Published var submitPassengersState: BookingCreateState = .idle
    private let createBookingUC = CreateBookingUseCase()
    
    // 🔥 NEW: Lưu id theo từng itinerary type để tái dùng cho API
    @Published var itineraryIds: [ItineraryType: String] = [:]
    // 🔥 NEW: Helper truy xuất nhanh
    var outboundItineraryId: String? { itineraryIds[.outbound] }
    var inboundItineraryId:  String? { itineraryIds[.inbound]  }
    
    //EXTRA SERVICES:
    
    // @Published var extraServices: [ExtraService] = [] // Dữ liệu về Extra Services
    @Published var extraServiceState: BookingCreateState = .idle
    private let fetchExtraServicesUseCase = FetchExtraServicesUseCase()
    // @Published var extraServicesByLeg: [TripLeg: [ExtraService]] = [:]
    // ✅ FIX CHUẨN - DỄ DEBUG - KHÔNG BAO GIỜ CRASH
    @Published var baggageServicesByLeg: [TripLeg: [ExtraService]] = [:]
    @Published var mealServicesByLeg: [TripLeg: [ExtraService]] = [:]
    
    
    @Published var includedBaggageByLeg: [TripLeg: Int] = [:]
    
    //Check Box from ContactInfo save PassengerInfo
    
    @Published var prefillPassengerFormFromContact: Bool = false
    
    // MEAL
    /// Lưu các chọn Meal theo key "depart|adult_1", "return|adult_2", ...
    // @Published var selectedMeals: [String: Set<String>] = [:]
    @Published var selectedMeals: [String: String?] = [:]
    
    // Lưu tổng tiền sau khi bấm Confirm ở ExtraMealView
    @Published var lastMealConfirm: (amount: Double, code: String)? = nil
    
    // ===== BAGGAGE (single choice per leg+pax) =====
    @Published var selectedBaggage: [String: String?] = [:]   // key: "depart|adult_1" -> serviceId (or nil)
    
    // Tổng tiền sau khi Confirm trong ExtraBaggageView
    @Published var lastBaggageConfirm: (amount: Double, code: String)? = nil
    // 🔧 [PATCH] Snapshot cho hiển thị ngoài Add-ons
    @Published var lastBaggageSelectedCount: Int = 0
    @Published var lastMealSelectedCount: Int = 0
    
    // VALIDATE
    @Published var revalidatePassportMandatory: Bool = false
    @Published var revalidateExtraServices: [ExtraService] = []
    @Published var revalidateExpiredAt: Date? = nil
    @Published var revalidateValid: Bool = true
    
    @Published var nationalityCodeSelected: String? = nil
    @Published var issueCountryCodeSelected: String? = nil
    /// Quy tắc cuối cùng để UI + validate dùng chung
    var requiresPassport: Bool { revalidatePassportMandatory }
    // Gọi sau khi biết hành trình (ví dụ từ SelectFlightViewModel)
    
    func toast(_ msg: String) { toastMessage = msg }
    func extraServices(of type: String) -> [ExtraService] {
        revalidateExtraServices.filter { $0.type.caseInsensitiveCompare(type) == .orderedSame }
    }
    
    // ✅ trạng thái biết/chưa biết theo type (Meal/Baggage)
    private enum ExtraStatus { case unknown, available, unavailable }
    @Published private var extraStatus: [String: ExtraStatus] = [:]
    
    // UC
    private let revalidateUC = RevalidateUseCase()
    
    // ✅ Toast top overlay
    @Published var toastMessage: String? = nil
    @Published var toastVisible: Bool = false
    @Published var titleReturnSheet: PassengerSheet = .contactInfo
    
    // ✅ Ghi nhớ khả dụng add-on theo type (Baggage/Meal)
    @Published private var hasExtraByType: [String: Bool] = [:]
    
    //✅ UP PRICE EXTRA
    private var postPriceUC: PostPriceDetailsUseCase { PostPriceDetailsUseCase() }
    
    // ✅ Lưu summary gần nhất (nếu cần debug/UI)
    @Published var lastBookingSummaryEnvelope: BookingSummaryEnvelope? = nil
    private let bookingSummaryUC = GetBookingSummaryUseCase()
    
    // Thời gian thanh toán còn lại sau khi submit passenger (từ PassengerInfoResponse)
    @Published public var passengerPaymentExpiresInSeconds: Int = 0
    @Published public var passengerPaymentRemainingSeconds: Int = 0
    @Published public var passengerPaymentExpiresAtMs: Int64? = nil
    
    @Published var isCheckingFeeChanged: Bool = false
    
    @Published var passengerEntries: [PassengerSlot: PassengerEntry] = [:]
    
    // HISTORY CONTACT
    
    @MainActor
    func fetchContactHistory() async {
        if isLoadingContactHistory { return }
        
        // ✅ đã có data rồi → chỉ show lại
        if hasLoadedContactHistory {
            //  showContactHistory = true
            return
        }
        
        isLoadingContactHistory = true
        defer { isLoadingContactHistory = false }
        
        do {
            let res = try await contactHistoryUseCase.execute()
            
            if res.success == false {
                return
            }
            
            self.contactHistory = res.data ?? []
            //  self.showContactHistory = true
            self.hasLoadedContactHistory = true   // ✅ cache
            
        } catch {
            print("❌ fetchContactHistory error:", error)
        }
    }
    
    @MainActor
    func applyContactHistory(_ item: ContactHistoryItem) {
        model.title = item.title
        model.firstName = item.firstName
        model.lastName = item.lastName
        model.email = item.email
        model.phoneNumber = item.phoneNumber
        model.phoneCode = item.dialCode ?? "+84"
        model.contactCountryCode = item.countryCode
        
        showContactHistory = false
    }
    //
    
    // FETCH HISTORY PASSENGER
    @MainActor
    func fetchPassengerHistory() async {
        if isLoadingPassengerHistory { return }
        
        // ✅ cache giống contact
        if hasLoadedPassengerHistory {
            return
        }
        
        isLoadingPassengerHistory = true
        defer { isLoadingPassengerHistory = false }
        
        do {
            let res = try await passengerHistoryUseCase.execute()
            
            if res.success == false {
                return
            }
            
            self.passengerHistory = res.data ?? []
            self.hasLoadedPassengerHistory = true
            
            print("✅ Passenger history loaded:", passengerHistory.count)
            
        } catch {
            print("❌ fetchPassengerHistory error:", error)
        }
    }
    
    @MainActor
    func applyPassengerHistory(_ item: PassengerHistoryItem) {
        // ===== BASIC =====
        passengerModel.title = item.title
        passengerModel.firstName = item.firstName
        passengerModel.lastName = item.lastName
        
        // ===== DOB =====
        dob = convertAPIToDDMMYYYY(item.dateOfBirth)
        
        // ===== NATIONALITY =====
        nationality = item.countryName ?? ""
        
        // ===== ID / PASSPORT =====
        if requiresPassport {
            passportNumber = item.passportNo ?? ""
            countryOfIssue = item.passportIssueCountryName ?? ""
            expiryDate = convertAPIToDDMMYYYY(item.passportExpiryDate)
        } else {
            idOrPassport = item.idCardPassportNo ?? item.passportNo ?? ""
        }
        
        // ===== HIDE DROPDOWN =====
        showPassengerHistory = false
    }
    
    func convertAPIToDDMMYYYY(_ value: String?) -> String {
        guard let value else { return "" }
        
        let input = DateFormatter()
        input.dateFormat = "yyyy-MM-dd"
        
        let output = DateFormatter()
        output.dateFormat = "dd/MM/yyyy"
        
        if let date = input.date(from: value) {
            return output.string(from: date)
        }
        
        return ""
    }
    
    //
    // FETCH API GET USER INFFO
    @MainActor
    func fetchUserProfile() async {
        
        //  guard !hasLoadedUserProfile else { return }
        
        do {
            let res = try await userProfileUseCase.execute()
            
            guard res.success == true else { return }
            
            hasLoadedUserProfile = true
            
            applyUserProfile(res.data)
            
        } catch {
            print("❌ fetchUserProfile error:", error)
        }
    }
    
    @MainActor
    func applyUserProfile(_ profile: UserProfile?) {
        guard let profile else { return }
        
        // Chỉ fill nếu có data (không override user nhập)
        if model.firstName.isEmpty {
            model.firstName = profile.firstName ?? ""
        }
        
        if model.lastName.isEmpty {
            model.lastName = profile.lastName ?? ""
        }
        
        if model.email.isEmpty {
            model.email = profile.email ?? ""
        }
        
        if model.phoneNumber.isEmpty {
            model.phoneNumber = profile.phoneNumber ?? ""
        }
        
        if model.title.isEmpty {
            model.title = profile.title ?? ""
        }
        
    }
    
    
    // Đếm baggage per leg: mỗi pax 0/1 service
    private func aggregateBaggageByLeg() -> [TripLeg: [String: Int]] {
        var out: [TripLeg: [String: Int]] = [:]
        for (k, v) in selectedBaggage {
            guard let sid = v, !sid.isEmpty else { continue }
            if k.hasPrefix("depart|")  { out[.depart, default: [:]][sid, default: 0] += 1 }
            if k.hasPrefix("return|")  { out[.return, default: [:]][sid, default: 0] += 1 }
        }
        return out
    }
    
    private func aggregateMealByLeg() -> [TripLeg: [String: Int]] {
        var out: [TripLeg: [String: Int]] = [:]

        for (k, v) in selectedMeals {
            guard let sid = v, !sid.isEmpty else { continue }

            if k.hasPrefix("depart|") {
                out[.depart, default: [:]][sid, default: 0] += 1
            }

            if k.hasPrefix("return|") {
                out[.return, default: [:]][sid, default: 0] += 1
            }
        }

        print("AGG MEAL:", out) // 🔥 debug

        return out
    }
    
    
    func buildItems(from input: [TripLeg: [String: Int]]) -> [PriceDetailsItem] {
        var items: [PriceDetailsItem] = []

        print("INPUT BUILD:", input)

        for (leg, services) in input {
            print("LEG:", leg)

            guard let itineraryId = itineraryId(for: leg) else {
                print("❌ NO ITINERARY FOR LEG:", leg)
                continue
            }

            for (sid, qty) in services {
                print("👉 ADD ITEM:", itineraryId, sid, qty)

                items.append(
                    PriceDetailsItem(
                        itineraryId: itineraryId,
                        serviceId: sid,
                        quantity: qty
                    )
                )
            }
        }

        print("FINAL ITEMS:", items)

        return items
    }
    
    // Body gửi priceDetails
    @MainActor
    func buildPriceDetailsRequestBody() -> PriceDetailsRequest {
        var all: [PriceDetailsItem] = []
        all += buildItems(from: aggregateBaggageByLeg())
        all += buildItems(from: aggregateMealByLeg())
        return .init(extraServices: all)
    }
    
    // Store lần gọi gần nhất (tuỳ UI dùng)
    @Published private(set) var lastPriceEnvelope: PriceDetailsEnvelope? = nil
    private var postCalculateFeeUC: PostCalculateFeeUseCase { PostCalculateFeeUseCase() }
    
    // CHECK TIME LOCAL START
    @Published var revalidateExpireAtMs: Int64?   // ⏱ mốc hết hạn (UTC)
    @Published var remainingSeconds: Int = 0
    @Published var showRevalidateExpiredSheet = false
    
    private var countdownTimer: Timer?
    
    // START
    
    // PAYMENT
    @Published var isResumingPayment: Bool = false
    @Published var showPaymentTimeoutPopup: Bool = false
    @Published var isPaymentLoading: Bool = false
    @Published var paymentError: String?
    
    func resetPaymentUIOnly() {
        showPaymentTimeoutPopup = false
        isPaymentLoading = false
        paymentError = nil
    }
    @Published var paymentSelectedCards: [SelectedCard] = []
    
    //
    // MARK: - Booking resume
    @Published var selectedDepartTicket: TicketTypeModel?
    @Published var selectedReturnTicket: TicketTypeModel?
    @Published var selectedCards: [SelectedCard] = []
    
    // MARK: - Booking Summary State (SOURCE OF TRUTH)
    @Published var summaryContact: BookingSummaryData.ContactInfo? = nil
    @Published var summaryPassengers: [BookingSummaryData.Passenger] = []
    @Published var flightSummaries: [FlightSummary] = []
    
    
    //END
    
    @Published var includedBaggageTextByLeg: [TripLeg: String] = [:]
    
    func processExtraServices(for leg: TripLeg, rawDtos: [ExtraServiceDTO]) {
        
        // 1️⃣ Cabin header
        if let cabin = ExtraServicesMapper.extractCabinHeader(from: rawDtos) {
            includedBaggageTextByLeg[leg] = CabinBaggageParser.displayText(from: cabin)
        } else {
            includedBaggageTextByLeg[leg] = ""
        }
        
        // 2️⃣ MAP THEO LEG (KHÔNG DÙNG GLOBAL)
        let mapped = ExtraServicesMapper.mapExtraServices(
            from: rawDtos,
            desiredType: "Baggage"
        )
        
        // ✅ FIX
        baggageServicesByLeg[leg] = mapped
        
    }
    
    
    enum PaymentEntrySource {
        case fromPassengerSubmit   // vừa submit passenger xong
        case resumeFromMyBooking   // continue payment
    }
    @Published var paymentEntrySource: PaymentEntrySource?
    // SELECTED CARD FROM MYBOOKING
    
    
    @MainActor
    func setupRevalidateCountdown(
        serverNowMs: Int64,
        expiresInSeconds: Int
    ) {
        let expireAt = serverNowMs + Int64(expiresInSeconds * 1000)
        revalidateExpireAtMs = expireAt
        
        updateRemainingTime()
        startCountdownTimer()
    }
    
    @MainActor
    func updateRemainingTime() {
        guard let expireAt = revalidateExpireAtMs else { return }
        
        let nowMs = Int64(Date().timeIntervalSince1970 * 1000)
        let diffMs = expireAt - nowMs
        
        if diffMs <= 0 {
            remainingSeconds = 0
            handleRevalidateExpired()
        } else {
            remainingSeconds = Int(diffMs / 1000)
        }
    }
    
    func resetAll() {
        hasLoadedUserProfile = false
        //  model = ContactModel() // hoặc reset field cần thiết
    }
    
    @MainActor
    func startCountdownTimer() {
        stopCountdownTimer()
        
        countdownTimer = Timer.scheduledTimer(
            withTimeInterval: 1,
            repeats: true
        ) { [weak self] _ in
            Task { @MainActor in
                self?.updateRemainingTime()
            }
        }
    }
    
    func stopCountdownTimer() {
        countdownTimer?.invalidate()
        countdownTimer = nil
    }
    
    @MainActor
    func handleRevalidateExpired() {
        stopCountdownTimer()
        
        // 🔥 chỉ bật nếu chưa bật
        guard showBookingFailedPopup == false else { return }
        
        failedBannerTitle = "Your session has expired"
        failedBannerSubtitle = "Your selected fares may no longer be valid due to inactivity. Please return to the flight selection page to choose the latest available fares."
        
        bookingFailedErrors = []  // optional
        lastBusinessError = nil
        showBookingFailedPopup = true
    }
    
    func observeAppLifecycle() {
        NotificationCenter.default.addObserver(
            forName: UIApplication.willEnterForegroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.updateRemainingTime()
        }
        
        NotificationCenter.default.addObserver(
            forName: UIApplication.didEnterBackgroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.stopCountdownTimer()
        }
    }
    
    //START
    private var putSupportBookingFeeUC: PutSupportBookingFeeUseCase {
        PutSupportBookingFeeUseCase()
    }
    
   // @MainActor
//    func notifyLeavePaymentSupportFee() async -> Bool {
//        guard let bid = bookingId, !bid.isEmpty else {
//            toast("Booking is not ready.")
//            return false
//        }
//        
//        do {
//            let env = try await putSupportBookingFeeUC.execute(bookingId: bid)
//            
//            if env.success {
//                print("✅ Support fee notified successfully")
//                return true
//            } else {
//                let dto = CommonAPIErrorDTO(
//                    code: env.code,
//                    message: env.message,
//                    localizedMessage: env.localizedMessage,
//                    success: env.success,
//                    traceId: env.traceId,
//                    currentTime: env.currentTime,
//                    errors: env.errors?.map {
//                        CommonAPIErrorDTO.ErrorItem(
//                            code: $0.code,
//                            message: $0.message,
//                            localizedMessage: $0.localizedMessage
//                        )
//                    }
//                )
//                
//                handleCommonAPIError(dto)
//            }
//            
//        } catch {
//            if case let APIError.api(dto) = error {
//                handleCommonAPIError(dto)
//            } else {
//                toast(error.localizedDescription)
//            }
//        }
//    }
    
    @MainActor
    func notifyLeavePaymentSupportFee() async -> Bool {
        guard let bid = bookingId, !bid.isEmpty else {
            toast("Booking is not ready.")
            return false
        }

        do {
            let env = try await putSupportBookingFeeUC.execute(bookingId: bid)
            print("🔥 backToEdit env =", env)
            print("🔥 env.success =", env.success)
            print("🔥 env.data =", env.data)

            if env.success {
                print("✅ Support fee notified successfully")
                return true
            }
            print("❌ ENV SUCCESS FALSE")

            let dto = CommonAPIErrorDTO(
                code: env.code,
                message: env.message,
                localizedMessage: env.localizedMessage,
                success: env.success,
                traceId: env.traceId,
                currentTime: env.currentTime,
                errors: env.errors?.map {
                    CommonAPIErrorDTO.ErrorItem(
                        code: $0.code,
                        message: $0.message,
                        localizedMessage: $0.localizedMessage
                    )
                }
            )

            handleCommonAPIError(dto)
            return false

        } catch {

            if case let APIError.api(dto) = error {
                handleCommonAPIError(dto)
            } else {
                toast(error.localizedDescription)
            }
            print("❌ CATCH =", error)
            
            return false
        }
    }
    
    
    //END
    
    @Published var isHandlingFareChange = false
    
    @MainActor
    func recalcAndPostPriceDetails(source: PriceRecalcSource = .general) async {
        guard let bid = bookingId, !bid.isEmpty else {
            toast("Booking is not ready.")
            return
        }
        
        let body = buildPriceDetailsRequestBody()
        
        do {
            let env = try await postPriceUC.execute(bookingId: bid, request: body)
            
            if env.success {
                // ✅ Success
                guard let data = env.data else { return }
                
                self.lastPriceEnvelope = env

                switch source {

                   case .baggage:
                       // chỉ update baggage UI
                       self.lastBaggageSelectedCount = data.baggageQuantity
                       self.setBaggageConfirmTotal(
                           amount: data.baggageTotalAmount,
                           code: data.currencyCode
                       )

                   case .meal:
                       // chỉ update meal UI
                       self.lastMealSelectedCount = data.mealQuantity
                       self.setMealConfirmTotal(
                           amount: data.mealTotalAmount,
                           code: data.currencyCode
                       )

                   case .general:
                       // full sync (payment / back / refresh)
                       self.lastBaggageSelectedCount = data.baggageQuantity
                       self.lastMealSelectedCount = data.mealQuantity

                       self.setBaggageConfirmTotal(
                           amount: data.baggageTotalAmount,
                           code: data.currencyCode
                       )

                       self.setMealConfirmTotal(
                           amount: data.mealTotalAmount,
                           code: data.currencyCode
                       )
                   }
                
                serviceFee   = data.serviceFee
                currencyCode = data.currencyCode
                applyPriceEnvelope(env)
                
            } else {
                // ❇️ Business error
                let dto = CommonAPIErrorDTO(
                    code: env.code,
                    message: env.message,
                    localizedMessage: env.localizedMessage,
                    success: env.success,
                    traceId: env.traceId,
                    currentTime: env.currentTime,
                    errors: env.errors?.map {
                        CommonAPIErrorDTO.ErrorItem(
                            code: $0.code,
                            message: $0.message,
                            localizedMessage: $0.localizedMessage
                        )
                    }
                )
                
                handleCommonAPIError(dto)
                
                let primaryCode = dto.resolvedCode()
                let message     = dto.resolvedMessage
                let (title, subtitle) = mapBanner(for: primaryCode)
                self.failedBannerTitle = title
                self.failedBannerSubtitle = subtitle
                
                if let errors = dto.errors, !errors.isEmpty {
                    self.bookingFailedErrors = errors.map {
                        CommonAPIErrorDetails(
                            code: $0.code ?? primaryCode,
                            message: $0.message ?? message,
                            localizedMessage: $0.localizedMessage ?? message,
                            field: nil
                        )
                    }
                } else {
                    self.bookingFailedErrors = [
                        CommonAPIErrorDetails(
                            code: primaryCode,
                            message: message,
                            localizedMessage: message,
                            field: nil
                        )
                    ]
                }
                
                self.lastBusinessError = self.bookingFailedErrors.first
                self.showBookingFailedPopup = true
                
                toast(message)
            }
            
        } catch {
            var dtoForBanner: CommonAPIErrorDTO? = nil
            
            // ✅ FIX QUAN TRỌNG
            if case let APIError.api(dto) = error {
                dtoForBanner = dto
                handleCommonAPIError(dto)
            }
            else if let dto = error as? CommonAPIErrorDTO {
                dtoForBanner = dto
                handleCommonAPIError(dto)
            }
            else if case let APIError.custom(message) = error {
                dtoForBanner = CommonAPIErrorDTO(
                    code: nil,
                    message: message,
                    localizedMessage: message,
                    success: false,
                    traceId: nil,
                    currentTime: nil,
                    errors: nil
                )
            }
            
            let primaryCode = dtoForBanner?.resolvedCode() ?? "UNKNOWN"
            let message     = dtoForBanner?.resolvedMessage ?? error.localizedDescription
            let (title, subtitle) = mapBanner(for: primaryCode)
            
            self.failedBannerTitle = title
            self.failedBannerSubtitle = subtitle
            
            if let errors = dtoForBanner?.errors, !errors.isEmpty {
                self.bookingFailedErrors = errors.map {
                    CommonAPIErrorDetails(
                        code: $0.code ?? primaryCode,
                        message: $0.message ?? message,
                        localizedMessage: $0.localizedMessage ?? message,
                        field: nil
                    )
                }
            } else {
                self.bookingFailedErrors = [
                    CommonAPIErrorDetails(
                        code: primaryCode,
                        message: message,
                        localizedMessage: message,
                        field: nil
                    )
                ]
            }
            
            self.lastBusinessError = self.bookingFailedErrors.first
            self.showBookingFailedPopup = true
            
            toast("Recalculate price failed: \(message)")
        }
    }
    
    @MainActor
    func recalcAndCalculateFeeUC() async {
        guard let bid = bookingId, !bid.isEmpty else {
            toast("Booking is not ready.")
            return
        }
        
        let body = buildPriceDetailsRequestBody()
        
        do {
            let env = try await postCalculateFeeUC.execute(bookingId: bid, request: body)
            
            if env.success {
                // ✅ Success
                guard let data = env.data else { return }
                
                self.lastPriceEnvelope = env
                lastBaggageSelectedCount = data.baggageQuantity
                lastMealSelectedCount    = data.mealQuantity
                setBaggageConfirmTotal(amount: data.baggageTotalAmount, code: data.currencyCode)
                setMealConfirmTotal(amount: data.mealTotalAmount,    code: data.currencyCode)
                serviceFee   = data.serviceFee
                currencyCode = data.currencyCode
                applyPriceEnvelope(env)
                
            } else {
                // ❇️ Business error
                let dto = CommonAPIErrorDTO(
                    code: env.code,
                    message: env.message,
                    localizedMessage: env.localizedMessage,
                    success: env.success,
                    traceId: env.traceId,
                    currentTime: env.currentTime,
                    errors: env.errors?.map {
                        CommonAPIErrorDTO.ErrorItem(
                            code: $0.code,
                            message: $0.message,
                            localizedMessage: $0.localizedMessage
                        )
                    }
                )
                
                handleCommonAPIError(dto)
                
                let primaryCode = dto.resolvedCode()
                let message     = dto.resolvedMessage
                let (title, subtitle) = mapBanner(for: primaryCode)
                self.failedBannerTitle = title
                self.failedBannerSubtitle = subtitle
                
                if let errors = dto.errors, !errors.isEmpty {
                    self.bookingFailedErrors = errors.map {
                        CommonAPIErrorDetails(
                            code: $0.code ?? primaryCode,
                            message: $0.message ?? message,
                            localizedMessage: $0.localizedMessage ?? message,
                            field: nil
                        )
                    }
                } else {
                    self.bookingFailedErrors = [
                        CommonAPIErrorDetails(
                            code: primaryCode,
                            message: message,
                            localizedMessage: message,
                            field: nil
                        )
                    ]
                }
                
                self.lastBusinessError = self.bookingFailedErrors.first
                self.showBookingFailedPopup = true
                
                toast(message)
            }
            
        } catch {
            // ❇️ FIX GỐC: unwrap đúng APIError.api
            var dtoForBanner: CommonAPIErrorDTO? = nil
            
            if case let APIError.api(dto) = error {
                dtoForBanner = dto
                handleCommonAPIError(dto)
            }
            else if let dto = error as? CommonAPIErrorDTO {
                dtoForBanner = dto
                handleCommonAPIError(dto)
            }
            else if case let APIError.custom(message) = error {
                dtoForBanner = CommonAPIErrorDTO(
                    code: nil,
                    message: message,
                    localizedMessage: message,
                    success: false,
                    traceId: nil,
                    currentTime: nil,
                    errors: nil
                )
            }
            
            let primaryCode = dtoForBanner?.resolvedCode() ?? "UNKNOWN"
            let message     = dtoForBanner?.resolvedMessage ?? error.localizedDescription
            let (title, subtitle) = mapBanner(for: primaryCode)
            self.failedBannerTitle = title
            self.failedBannerSubtitle = subtitle
            
            if let errors = dtoForBanner?.errors, !errors.isEmpty {
                self.bookingFailedErrors = errors.map {
                    CommonAPIErrorDetails(
                        code: $0.code ?? primaryCode,
                        message: $0.message ?? message,
                        localizedMessage: $0.localizedMessage ?? message,
                        field: nil
                    )
                }
            } else {
                self.bookingFailedErrors = [
                    CommonAPIErrorDetails(
                        code: primaryCode,
                        message: message,
                        localizedMessage: message,
                        field: nil
                    )
                ]
            }
            
            self.lastBusinessError = self.bookingFailedErrors.first
            self.showBookingFailedPopup = true
            
            toast("Recalculate fee failed: \(message)")
        }
    }
    
    // ✅ NEW: State lấy từ API priceDetails
    @Published var priceLines: [PriceLine] = []
    @Published var priceCurrency: String = "USD"
    @Published var priceServiceFee: Double = 0
    @Published var priceOriginalAmount: Double = 0
    @Published var priceTotalAmount: Double = 0
    @Published var priceBaggageQuantity: Int = 0
    @Published var priceBaggageTotalAmount: Double = 0
    @Published var priceMealQuantity: Int = 0
    @Published var priceMealTotalAmount: Double = 0
    @Published var lastPriceTraceId: String?
    @Published var lastPriceAt: Int64?
    @Published var slotUsingContactForPassenger: PassengerSlot? = nil
    
    @MainActor
    private func applyPriceEnvelope(_ env: PriceDetailsEnvelope) {
        guard let d = env.data else {
            toast("Error: Missing data from API response.")
            return
        }
        self.lastPriceEnvelope = env
        self.lastPriceTraceId = env.traceId
        self.lastPriceAt = env.currentTime
        
        // Áp dụng dữ liệu từ API vào các state
        self.priceLines = d.priceDetails
        self.priceBaggageQuantity = d.baggageQuantity
        self.priceMealQuantity = d.mealQuantity
        
        // Áp dụng giá trị làm tròn vào các trường cần thiết
        self.priceBaggageTotalAmount = round2(d.baggageTotalAmount)
        self.priceMealTotalAmount = round2(d.mealTotalAmount)
        self.priceOriginalAmount = round2(d.originalAmount)
        self.priceServiceFee = round2(d.serviceFee)
        self.priceTotalAmount = round2(d.totalAmount)
        // Cập nhật đơn vị tiền tệ
        self.priceCurrency = d.currencyCode
        // Đồng bộ lại các trường cũ trong ViewModel
        self.currencyCode = d.currencyCode  // field sẵn có trong VM
        self.serviceFee = round2(d.serviceFee) // field sẵn có trong VM
    }
    
    // ✅ NEW: làm tròn 2 chữ số
    private func round2(_ x: Double) -> Double {
        (x * 100).rounded() / 100.0
    }
    //✅ UP PRICE EXTRA - END
    func toast(_ msg: String, autoHideAfter seconds: Double = 5.0) {
        toastMessage = msg
        withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
            toastVisible = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds) {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
                self.toastVisible = false
            }
        }
        
    }
    
    // Cho AddOnsSection check nhanh (dựa theo kết quả gần nhất)
    func hasExtraServices(type: String) -> Bool {
        if case .available? = extraStatus[type] { return true }
        return false
    }
    func isExtrasKnown(type: String) -> Bool {
        extraStatus[type] != nil && !(extraStatus[type] == .unknown)
    }
    
    func baggageConfirmSelectedCountFormatted() -> String {
        let n = lastBaggageSelectedCount
        return "\(n) × Baggages selected"
    }
    
    func setMealConfirmTotal(amount: Double, code: String) {
        lastMealConfirm = (amount, code)
    }
    
    // Chuẩn format y hệt bottom bar
    func mealConfirmTotalFormatted() -> String {
        guard let t = lastMealConfirm else { return "" }
        let sym = PriceUtils.symbol(for: t.code)
        return sym + PriceUtils.formatAmount(t.amount, fractionDigits: 2)
    }
    // (tuỳ chọn) nếu muốn show số đã chọn:
    func mealGlobalCount() -> Int {
        selectedMeals.values.reduce(0) { $0 + $1!.count }
    }
    /// Build key: "depart|{paxKey}" hoặc "return|{paxKey}"
    
    func mealKey(leg: TripLeg, paxKey: String?) -> String {
        let legKey = (leg == .depart) ? "depart" : "return"
        let pax = paxKey ?? "unknown"
        return "\(legKey)|\(pax)"
    }
    
    func getMealSelection(for leg: TripLeg, paxKey: String?) -> String? {
        selectedMeals[mealKey(leg: leg, paxKey: paxKey)] ?? nil
    }
   

    
    func setMealSelection(for leg: TripLeg, paxKey: String?, serviceId: String?) {
        guard let paxKey else { return }
        let k = "\(leg == .depart ? "depart" : "return")|\(paxKey)"

        // 🔥 luôn overwrite
        selectedMeals[k] = nil
        selectedMeals[k] = serviceId
    }
  
    
    func toggleMealSelection(for leg: TripLeg, paxKey: String?, serviceId: String) {
        let k = mealKey(leg: leg, paxKey: paxKey)
        
        if selectedMeals[k] == serviceId {
            selectedMeals.removeValue(forKey: k) // bỏ chọn
        } else {
            selectedMeals[k] = serviceId // chọn mới
        }
    }
    
    func totalMealAmount(for leg: TripLeg, paxKey: String?) -> (amount: Double, code: String) {
        
        guard let id = getMealSelection(for: leg, paxKey: paxKey) else {
            return (0, currencyCode)
        }
        
        let services = mealServicesByLeg[leg] ?? []
        
        guard let svc = services.first(where: { $0.id == id }) else {
            return (0, currencyCode)
        }
        
        return (svc.amount, svc.currencyCode)
    }
    
    // ====== Khởi tạo (giữ nguyên, chỉ thêm 2 mảng mới đã set default ở trên) ======
    init(model: ContactInfoModel = ContactInfoModel()) {
        self.model = model
        self.adultPrice  = PriceDetailModel(passengerType: "ADT", quantity: 1, currencyCode: "USD", baseFare: 200, taxes: 20)
        self.childPrice  = PriceDetailModel(passengerType: "CHD", quantity: 0, currencyCode: "USD", baseFare: 120, taxes: 12)
        self.infantPrice = PriceDetailModel(passengerType: "INF", quantity: 0, currencyCode: "USD", baseFare: 50,  taxes: 5)
        
        self.addOns = [
            AddOnModel(title: "Baggage", subtitle: "Need extra baggage for your flight? Buy now for the best price.", imageName: "baggage", quantity: 1, price: 20, currencyCode: "USD"),
            AddOnModel(title: "Meal",    subtitle: "Enjoy new food and drinks on board.", imageName: "meal", quantity: 1, price: 10, currencyCode: "USD")
        ]
        self.selectedMeals = [:]
        self.baggageServicesByLeg = [:]
        self.mealServicesByLeg = [:]
        self.selectedAreaCode = nil
        self.selectedAreaCode = areaCodes.first
        self.model.phoneCode = areaCodes.first?.code ?? ""
    }


    // ====== Totals (giữ nguyên) ======
    private func fareTotal(for model: PriceDetailModel) -> Double {
        Double(model.quantity) * (model.baseFare + model.taxes)
    }
    var passengersTotal: Double { fareTotal(for: adultPrice) + fareTotal(for: childPrice) + fareTotal(for: infantPrice) }
    var addOnsTotal: Double { addOns.reduce(0) { $0 + Double($1.quantity) * $1.price } }
    var total: Double { passengersTotal + addOnsTotal + serviceFee }

    // ====== Email regex (giữ nguyên) ======
    private func isValidEmail(_ email: String) -> Bool {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let regex = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: trimmed)
    }

    // ====== Contact errors (giữ nguyên) ======
    var contactTitleError: String? {
        guard shouldShowContactErrors else { return nil }
        return model.title.isEmpty ? "Title is required" : nil
    }
    
    var contactFirstNameError: String? {
        guard shouldShowContactErrors else { return nil }
        return validateFirstName(model.firstName, field: "First name")
    }
    var contactLastNameError: String? {
        guard shouldShowContactErrors else { return nil }
        return validateName(model.lastName, field: "Last name")
    }
    
    var contactPhoneError: String? {
        guard shouldShowContactErrors else { return nil }
        return validatePhoneNumber(model.phoneNumber)
    }
    var contactEmailError: String? {
        guard shouldShowContactErrors else { return nil }
        let trimmed = model.email.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return "Email is required" }
        if !isValidEmail(trimmed) { return "Enter a valid Email" }
        return nil
    }
    
    var contactAreaCodeError: String? {
        guard shouldShowContactErrors else { return nil }

        // nếu không required → không validate
        guard isAreaCodeRequired else { return nil }

        let value = model.areaCode.trimmingCharacters(in: .whitespacesAndNewlines)

        // 1) required
        if value.isEmpty {
            return "Area code is required"
        }

        // 2) chỉ lấy số (an toàn hơn nếu user paste)
        let digits = value.filter { $0.isNumber }

        // 3) nếu có ký tự không phải số
        if digits.count != value.count {
            return "Invalid area code format"
        }

        // 4) min 1 digit (optional nhưng rõ ràng)
        if digits.count < 1 {
            return "Area code is required"
        }

        // 5) max 5 digits
        if digits.count > 5 {
            return "Area code must be no more than 5 digits"
        }

        return nil
    }
    
    var contactPostalCodeError: String? {
        guard shouldShowContactErrors else { return nil }
        guard isPostalCodeRequired else { return nil }

        let raw = model.postalCode

        let cleaned = raw
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\\s+", with: "", options: .regularExpression)

        if cleaned.isEmpty {
            return "Postal code is required"
        }

        let allowed = CharacterSet.alphanumerics
        if cleaned.unicodeScalars.contains(where: { !allowed.contains($0) }) {
            return "Postal code format is invalid"
        }

        if cleaned.count < 3 {
            return "Postal code must be at least 3 characters"
        }

        if cleaned.count > 10 {
            return "Postal code must be no more than 10 characters"
        }

        return nil
    }
    
    @Published var requiredFields: [String] = []

    // tiện dùng
    var isAreaCodeRequired: Bool {
        requiredFields.contains("AreaCode")
    }

    var isPostalCodeRequired: Bool {
        requiredFields.contains("PostCode")
    }

    // ====== Passenger errors (giữ nguyên) ======
    var passengerTitleError: String? {
        guard shouldShowPassengerErrors else { return nil }
        return passengerModel.title.isEmpty ? "Title is required" : nil
    }

    var passengerFirstNameError: String? {
        guard shouldShowPassengerErrors else { return nil }
        return validateFirstName(passengerModel.firstName, field: "First name")
    }
    var passengerLastNameError: String? {
        guard shouldShowPassengerErrors else { return nil }
        return validateName(passengerModel.lastName, field: "Last name")
    }
    
    var dobError: String? {
        guard shouldShowPassengerErrors else { return nil }
        return dob.isEmpty ? "Date of birth is required" : nil
    }
    var nationalityError: String? {
        guard shouldShowPassengerErrors else { return nil }
        return nationality.isEmpty ? "Nationality is required" : nil
    }

    var idOrPassportError: String? {
        guard shouldShowPassengerErrors else { return nil }
        if requiresPassport {
            return nil   // quốc tế dùng field Passport riêng
        } else {
            return validateIdOrPassportDigitsOnly(idOrPassport)
        }
    }
    
    var passportNumberError: String? {
        guard shouldShowPassengerErrors, requiresPassport else { return nil }
        return validatePassportNumber(passportNumber)
    }
    
    var countryOfIssueError: String? {
        guard shouldShowPassengerErrors else { return nil }
        return requiresPassport && countryOfIssue.isEmpty ? "Country of issue is required" : nil
    }

//    var expiryDateError: String? {
//        guard shouldShowPassengerErrors else { return nil }
//        guard requiresPassport else { return nil }
//
//        let trimmed = expiryDate.trimmingCharacters(in: .whitespacesAndNewlines)
//        if trimmed.isEmpty {
//            return "Passport expiry date is required."
//        }
//
//        // Parse date
//        guard let exp = dateFromDDMMYYYY(trimmed) else {
//            return "Invalid passport expiry date (dd/MM/yyyy)."
//        }
//
//        let expDay = startOfDay(exp)
//        let today = startOfDay(Date())
//
//        // ❌ Rule 1: Không cho ngày quá khứ
//        if expDay < today {
//            return "Passport expiry date cannot be in the past."
//        }
//
//        // ❌ Rule 2: Nếu có departure date → phải >= 6 tháng
//        if let dep = departureDate {
//            let depDay = startOfDay(dep)
//
//            if let threshold = Calendar.current.date(byAdding: .month, value: 6, to: depDay) {
//                if expDay < threshold {
//                    return "Passport must be valid for at least 6 months after your departure date."
//                }
//            }
//        }
//
//        return nil
//    }
    
    var expiryDateError: String? {

        guard shouldShowPassengerErrors else { return nil }
        guard requiresPassport else { return nil }

        let trimmed = expiryDate.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        if trimmed.isEmpty {
            return "Passport expiry date is required."
        }

        guard let exp = dateFromDDMMYYYY(trimmed) else {
            return "Invalid passport expiry date (dd/MM/yyyy)."
        }

        let expDay = startOfDay(exp)
        let today = startOfDay(Date())

        if expDay < today {
            return "Passport expiry date cannot be in the past."
        }

        let baseDate: Date

        if isRoundTripBooking,
           let returnDate {

            baseDate = startOfDay(returnDate)

        } else if let departureDate {

            baseDate = startOfDay(departureDate)

        } else {

            return nil
        }

        guard let threshold = Calendar.current.date(
            byAdding: .month,
            value: 6,
            to: baseDate
        ) else {
            return nil
        }

        if expDay < threshold {
            return "Passport must be valid for at least 6 months after your trip."
        }

        return nil
    }
    
    // ====== Validate (giữ nguyên) ======
    @discardableResult
    
    func validateContactFields() -> Bool {

        shouldShowContactErrors = true

        var isValid = true

        // ===============================
        // DEFAULT FIELD
        // ===============================
        if contactTitleError != nil { isValid = false }
        if contactFirstNameError != nil { isValid = false }
        if contactLastNameError != nil { isValid = false }
        if contactPhoneError != nil { isValid = false }
        if contactEmailError != nil { isValid = false }

        // ===============================
        // DYNAMIC FIELD (API)
        // ===============================
        if isAreaCodeRequired {
            if contactAreaCodeError != nil {
                isValid = false
            }
        }

        if isPostalCodeRequired {
            if contactPostalCodeError != nil {
                isValid = false
            }
        }

        return isValid
    }

    
    @discardableResult
    func validatePassengerFields() -> Bool {
        shouldShowPassengerErrors = true

        let baseErrors =
            (passengerTitleError != nil) ||
            (passengerFirstNameError != nil) ||
            (passengerLastNameError != nil) ||
            (dobError != nil) ||
            (nationalityError != nil)

        if requiresPassport {
            let passErrors =
                (passportNumberError != nil) ||
                (countryOfIssueError != nil) ||
                (expiryDateError != nil)
            return !(baseErrors || passErrors)
        } else {
            // nội địa: chỉ cần tên/DOB/nationality + ít nhất ID hoặc số passport
            let idEither = (idOrPassportError != nil)
            return !(baseErrors || idEither)
        }
    }
    
    // ====== Reset (giữ nguyên) ======
    func resetContactInfo() {
        model = ContactInfoModel()
        selectedAreaCode = areaCodes.first
        model.phoneCode = areaCodes.first?.code ?? ""
        shouldShowContactErrors = false
        
        // 🔥 THÊM 4 DÒNG NÀY
          isContactSaved = false
          model.useForPassenger = false
          slotUsingContactForPassenger = nil
          prefillPassengerFormFromContact = false
    }

    func resetPassengerFields() {
        passengerModel.title = ""
        passengerModel.firstName = ""
        passengerModel.lastName = ""
        dob = ""
        nationality = ""
        idOrPassport = ""
        passportNumber = ""
        countryOfIssue = ""
        expiryDate = ""
        shouldShowPassengerErrors = false
        nationalityCodeSelected  = nil
        issueCountryCodeSelected = nil
    }

    // ====== Persistence (giữ nguyên) ======
    func save(context: ModelContext) {
        context.insert(model)
        try? context.save()
    }

    // ====== Helpers ngày (giữ nguyên) ======
    func formatDDMMYYYY(_ date: Date) -> String {

        let f = DateFormatter()

        f.calendar = dobCalendar

        f.locale = Locale(identifier: "en_US_POSIX")

        f.timeZone = TimeZone(secondsFromGMT: 0)

        f.dateFormat = "dd/MM/yyyy"

        return f.string(from: date)
    }
    
    
    func dateFromDDMMYYYY(_ s: String) -> Date? {

        guard !s.isEmpty else { return nil }

        let f = DateFormatter()

        f.calendar = dobCalendar

        f.locale = Locale(identifier: "en_US_POSIX")

        f.timeZone = TimeZone(secondsFromGMT: 0)!

        f.dateFormat = "dd/MM/yyyy"

        return f.date(from: s)
    }

    // ====== Exposed formatted (giữ nguyên) ======
    var fullNameUppercased: String {
        model.fullNameUppercased(order: .eastern)
    }
    var phoneDisplay: String { model.phoneDisplay }

    static func uniqueAreaCodes(from countries: [Country]) -> [AreaCode] {
        var seen = Set<String>()
        var out: [AreaCode] = []

        for c in countries {
            guard let dial = c.dialCode, !dial.isEmpty else { continue }
            if seen.contains(dial) { continue }
            seen.insert(dial)

            out.append(
                AreaCode(
                    code: dial,
                    country: c.name,
                    flag: c.flag ?? "flag",
                    alpha2: c.code      // ⬅️ rất quan trọng
                )
            )
        }

        return out.sorted { $0.country < $1.country }
    }
    private var searchCountriesUseCase: SearchCountriesUseCase { SearchCountriesUseCase() }

    func resetCountrySearch() {
        countrySearchDebounceTask?.cancel()
        countryInflightTask?.cancel()
        countryResults = []
        areaCodesFromAPI = []
    }
    func onCountrySearchTextChanged(_ raw: String) {
        countrySearchDebounceTask?.cancel()

        let query = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        // < 2 ký tự thực → clear & dừng
        if query.replacingOccurrences(of: " ", with: "").count < 2 {
            resetCountrySearch()
            return
        }
        countrySearchDebounceTask = Task { [weak self] in
            guard let self else { return }
            // Debounce ~280ms
            try? await Task.sleep(nanoseconds: 280_000_000)
            guard !Task.isCancelled else { return }

            // Huỷ request cũ
            self.countryInflightTask?.cancel()

            let task = Task { () -> [Country] in
                try await self.searchCountriesUseCase.execute(searchKey: query)
            }
            self.countryInflightTask = task

            do {
                let countries = try await task.value
                guard !Task.isCancelled else { return }
                await MainActor.run {
                    self.countryResults = countries
                    // areaCodesFromAPI tự cập nhật ở didSet
                }
            } catch is CancellationError {
                // ignore
            } catch {
                await MainActor.run {
                    self.countryResults = []
                    self.areaCodesFromAPI = []
                }
            }
        }
    }
    
    // ===== Preload full list (không searchKey) =====
       @MainActor
       func loadAllCountries(selectDefaultVN: Bool = true) async {
           do {
               let list = try await searchCountriesUseCase.execute(searchKey: "")
               self.countryResults = list
               
               // map ra AreaCodeFromAPI luôn có alpha2
                let ac = Self.uniqueAreaCodes(from: list)
                self.areaCodesFromAPI = ac
               
               if selectDefaultVN,
                  let vn = Self.uniqueAreaCodes(from: list).first(where: { $0.code == "+84" }) {
                   self.selectedAreaCode = vn
                   self.model.phoneCode = vn.code
                   self.model.contactCountryCode = vn.alpha2       // ✅
               }
           } catch {
               self.countryResults = []
               self.areaCodesFromAPI = []
           }
       }
    // PassengerInfoViewModel (helper)
    func resolveCountryCodeByDial(_ dial: String) -> String? {
        // Ưu tiên list từ API vì chứa code & dialCode
        if let c = countryResults.first(where: { $0.dialCode == dial }) {
            return c.code
        }
        return nil
    }

    
    private func dateFromDDMMMYYYY(_ s: String) -> Date? {

        let f = DateFormatter()

        f.calendar = dobCalendar

        f.locale = Locale(identifier: "en_US_POSIX")

        f.timeZone = TimeZone(secondsFromGMT: 0)!   // ✅ THÊM

        f.dateFormat = "dd MMM yyyy"

        return f.date(from: s)
    }
    

    private func startOfDay(_ d: Date) -> Date { Calendar.current.startOfDay(for: d) }
    private func addMonths(_ m: Int, to d: Date) -> Date? {
        Calendar.current.date(byAdding: .month, value: m, to: d)
    }
    
    
    func setDepartureDate(fromDepartCard card: UpPriceCardModel?) {

        guard let card else { return }

        print("✅ NGÀY ĐI", card.departDateText)

        if let d = dateFromDDMMMYYYY(card.departDateText) {

            let normalized = normalizedDate(d)

            departureDate = normalized

            print("✅ departureDate SET =", normalized)
        }
    }
    
    func setReturnDate(fromReturnCard card: UpPriceCardModel?) {

        guard let card else { return }

        print("✅ NGÀY VỀ", card.arriveDateText)

        if let d = dateFromDDMMMYYYY(card.arriveDateText) {

            let normalized = normalizedDate(d)

            returnDate = normalized

            print("✅ returnDate SET =", normalized)
        }
    }

    
    @MainActor

    func attach(homeVM: HomeViewModel) {

        isRoundTripBooking = homeVM.isRoundTripReturn

        departureDate = normalizedDate(homeVM.departDate)

        if let r = homeVM.returnDate {
           // returnDate = cal.startOfDay(for: r)
            returnDate = normalizedDate(r)
        } else {
            returnDate = nil
        }

        print("""
        =========================
        ✅ HOME DATE ATTACHED
        isRoundTrip = \(isRoundTripBooking)
        departure = \(String(describing: departureDate))
        return    = \(String(describing: returnDate))
        =========================
        """)
    }
    
       func parseSlot(from label: String) -> PassengerSlot? {
           let s = label.lowercased()
           if s.contains("adult"), let i = Int(s.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()) {
               return .adult(i)
           }
           if s.contains("child"), let i = Int(s.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()) {
               return .child(i)
           }
           if s.contains("infant"), let i = Int(s.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()) {
               return .infant(i)
           }
           return nil
       }
    
    
    func loadForm(from entry: PassengerEntry?) {
        if let e = entry {
            passengerModel.title     = e.title
            passengerModel.firstName = e.firstName
            passengerModel.lastName  = e.lastName
            dob                      = e.dob
            nationality              = e.nationality
            idOrPassport             = e.idOrPassport
            passportNumber           = e.passportNumber
            countryOfIssue           = e.countryOfIssue
            expiryDate               = e.expiryDate
            nationalityCodeSelected  = e.nationalityCode
            issueCountryCodeSelected = e.countryOfIssueCode ?? e.passportIssueCountryCode
        } else {
            resetPassengerFields()
        }
        shouldShowPassengerErrors = false
    }

    // Tạo key lưu slot
      private func key(for slot: PassengerSlot) -> String {
          switch slot {
          case .adult(let i):  return "adult_\(i)"
          case .child(let i):  return "child_\(i)"
          case .infant(let i): return "infant_\(i)"
          }
      }

    // Save form vào slot; trả về true nếu hợp lệ
    @discardableResult
    func saveCurrentForm(to slot: PassengerSlot) -> Bool {
        guard validatePassengerFields() else { return false }
        let entry = PassengerEntry(
            slot: slot,
            slotKey: key(for: slot),
            title: passengerModel.title,
            firstName: passengerModel.firstName,
            lastName: passengerModel.lastName,
            dob: dob,
            nationality: nationality,
            nationalityCode: nationalityCodeSelected ?? "",
            idOrPassport: idOrPassport,
            passportNumber: passportNumber,
            countryOfIssue: countryOfIssue,
            countryOfIssueCode: issueCountryCodeSelected ?? "",
            expiryDate: expiryDate,
            passportIssueCountryCode: issueCountryCodeSelected
                ?? ""
        )
        passengers[slot] = entry
        return true
    }
    // Lấy entry theo slot
    func entry(for slot: PassengerSlot) -> PassengerEntry? { passengers[slot] }

    @MainActor
    func buildBookingPayload(selectVM: SelectFlightViewModel) -> BookingCreateRequest? {
        // ✅ BẮT BUỘC: đã chọn ticket?
        guard let depTicket = selectVM.selectedDepartTicket else {
            // bạn có thể toast ở đây nếu muốn
            return nil
        }
        let retTicket = selectVM.selectedReturnTicket

        // ✅ searchId: ưu tiên của chiều đi; fallback session
        // (nếu bạn muốn lấy từ card/ticket thì giữ nguyên dep.searchId như trước)
        guard let depFlight = selectVM.selectedDepartFlight else { return nil }
        let searchId = depFlight.searchId.isEmpty ? (selectVM.currentSessionId ?? "") : depFlight.searchId
        guard !searchId.isEmpty else { return nil }

        // ✅ flightSessionId bắt buộc
        guard let flightSessionId = selectVM.currentFlightSessionId, !flightSessionId.isEmpty else { return nil }

        // ✅ bookingInfos dùng TICKET ID thay vì flight id
        var infos: [BookingInfoPayload] = [
            .init(flightId: depTicket.id, itineraryType: .outbound) // << ticket id
        ]
        let tripType: String
        if let rTicket = retTicket {
            infos.append(.init(flightId: rTicket.id, itineraryType: .inbound)) // << ticket id
            tripType = "Return"
        } else {
            tripType = "OneWay"
        }

        return BookingCreateRequest(
            flightSessionId: flightSessionId,
            searchId: searchId,
            bookingInfos: infos,
            tripType: tripType
        )
    }
    
    @MainActor
    func createBooking(selectVM: SelectFlightViewModel) async -> Bool {
        guard let payload = buildBookingPayload(selectVM: selectVM) else {
            bookingState = .error("Missing required booking data (flightSessionId/searchId or selected flights).")
            return false
        }

        bookingState = .loading

        do {
            let data = try await createBookingUC.execute(payload)

            bookingState = .success(data)
            // ✅ FIX: clear error state nếu trước đó có lỗi
            self.showBookingFailedPopup = false
            self.bookingFailedErrors = []
            self.lastBusinessError = nil
            //
            
            self.bookingId = data.bookingId
            self.hasInitialBooking = true

            var map: [ItineraryType: String] = [:]
            for info in data.itineraryInfos {
                map[info.type] = info.id
            }
            self.itineraryIds = map

            // ✅ Revalidate & cache
            let ok = await self.revalidateAndCache()
            if !ok {
                // revalidate fail → popup đã show trong handleCommonAPIError
                return false
            }

            return true

        } catch {
            
            // ✅ 1. Detect NETWORK GLITCH (QUAN TRỌNG)
                if let urlError = error as? URLError {
                    switch urlError.code {
                    case .notConnectedToInternet,
                         .networkConnectionLost,
                         .timedOut,
                         .cannotFindHost,
                         .cannotConnectToHost:

                        print("⚠️ Network glitch detected → ignore popup")

                        // ❗ KHÔNG show popup
                        bookingState = .idle
                        return false

                    default:
                        break
                    }
                }
            
            
            // ❇️ FIX GỐC: unwrap đúng error
            var dtoForBanner: CommonAPIErrorDTO? = nil

            // 1️⃣ APIError.api(dto) — QUAN TRỌNG NHẤT
            if case let APIError.api(dto) = error {
                dtoForBanner = dto
                handleCommonAPIError(dto)
            }
            // 2️⃣ Lỡ có chỗ throw thẳng DTO
            else if let dto = error as? CommonAPIErrorDTO {
                dtoForBanner = dto
                handleCommonAPIError(dto)
            }
            // 3️⃣ APIError.custom(message)
            else if case let APIError.custom(message) = error {
                dtoForBanner = CommonAPIErrorDTO(
                    code: nil,
                    message: message,
                    localizedMessage: message,
                    success: false,
                    traceId: nil,
                    currentTime: nil,
                    errors: nil
                )
            }

            // 4️⃣ Fallback banner / popup
            let primaryCode = dtoForBanner?.resolvedCode() ?? "UNKNOWN"
            let message     = dtoForBanner?.resolvedMessage ?? error.localizedDescription
            let (title, subtitle) = mapBanner(for: primaryCode)
            self.failedBannerTitle = title
            self.failedBannerSubtitle = subtitle

            if let errors = dtoForBanner?.errors, !errors.isEmpty {
                self.bookingFailedErrors = errors.map {
                    CommonAPIErrorDetails(
                        code: $0.code ?? primaryCode,
                        message: $0.message ?? message,
                        localizedMessage: $0.localizedMessage ?? message,
                        field: nil
                    )
                }
            } else {
                self.bookingFailedErrors = [
                    CommonAPIErrorDetails(
                        code: primaryCode,
                        message: message,
                        localizedMessage: message,
                        field: nil
                    )
                ]
            }

            self.lastBusinessError = self.bookingFailedErrors.first
            self.showBookingFailedPopup = true

            bookingState = .error(message)
            toast(message)

            return false
        }
    }

    func itineraryId(for leg: TripLeg) -> String? {
           switch leg {
           case .depart: return outboundItineraryId
           case .return: return inboundItineraryId
           }
       }
    
    @MainActor
    func fetchExtraServices(
        bookingId: String,
        type: ExtraServiceType
    ) async {

        do {
            let envelope = try await fetchExtraServicesUseCase.fetchExtraEnvelope(
                bookingId: bookingId,
                type: type.rawValue
            )

            mapAllLegs(envelope: envelope, type: type)

        } catch {
            print("❌ error:", error)
        }
    }
    
    @MainActor private func mapAllLegs(
        envelope: ExtraServicesEnvelope,
        type: ExtraServiceType
    ) {

        let map: [(TripLeg, String?)] = [
            (.depart, departFlightId),
            (.return, returnFlightId)
        ]

        for (leg, flightId) in map {

            guard let fid = flightId,
                  let raw = envelope.data[fid],
                  !raw.isEmpty else {
                applyEmpty(type: type, leg: leg)
                continue
            }
            
            // ✅ ADD CHỖ NÀY
               if type == .baggage {
                   updateIncludedBaggage(from: envelope, leg: leg)
               }

            let mapped = ExtraServicesMapper.map(
                envelope: envelope,
                preferBookingId: fid,
                desiredType: type.rawValue
            )

            applyData(type: type, leg: leg, data: mapped)
            print("LEG:", leg)
            print("FID:", fid)
            print("RAW COUNT:", raw.count)
        }
    }
    
    
    private func applyData(
        type: ExtraServiceType,
        leg: TripLeg,
        data: [ExtraService]
    ) {
        switch type {

        case .meal:
            mealServicesByLeg[leg] = data
            print("MEAL DATA:",mealServicesByLeg[leg])

        case .baggage:
            baggageServicesByLeg[leg] = data
            print("BAGGAGE DATA:",baggageServicesByLeg[leg])
        }
    }
    
    private func applyEmpty(
        type: ExtraServiceType,
        leg: TripLeg
    ) {
        switch type {

        case .meal:
            mealServicesByLeg[leg] = []

        case .baggage:
            baggageServicesByLeg[leg] = []
        }
    }
    
    
    @MainActor
    func tryFetchExtraServices(type: String, for leg: TripLeg) async {
        guard let id = bookingId else { return }

        do {
            let envelope = try await fetchExtraServicesUseCase.fetchExtraEnvelope(
                bookingId: id,
                type: type
            )

            let flightId: String? = {
                switch leg {
                case .depart: return departFlightId
                case .return: return returnFlightId 
                }
            }()

            guard let fid = flightId,
                  let raw = envelope.data[fid],
                  !raw.isEmpty else {

                setHasExtra(type: type, leg: leg, value: false)
                return
            }

            // ✅ MAP CHUẨN THEO flightId (FIX CHÍNH)
            let mapped = ExtraServicesMapper.map(
                envelope: envelope,
                preferBookingId: fid,
                desiredType: type
            )


            if type == "Baggage" {
                baggageServicesByLeg[leg] = mapped   // ✅
            } else {
                mealServicesByLeg[leg] = mapped      // ✅
            }

            setHasExtra(type: type, leg: leg, value: !mapped.isEmpty)

        } catch {
            toast("Cannot load \(type): \(error.localizedDescription)")
        }
    }
    
    
    private func setHasExtra(type: String, leg: TripLeg, value: Bool) {
        switch type {
        case "Meal":
            if leg == .depart {
                departHasMeal = value
            } else {
                returnHasMeal = value
            }
        case "Baggage":
            if leg == .depart {
                departHasBaggage = value
            } else {
                returnHasBaggage = value
            }
        default:
            break
        }
    }
    
    @MainActor
    func updateIncludedBaggage(
        from envelope: ExtraServicesEnvelope,
        leg: TripLeg
    ) {

        // ===============================
        // 1️⃣ LẤY FLIGHT ID TỪ REVALIDATE (CHUẨN)
        // ===============================
        let flightId: String?

        switch leg {
        case .depart:
            flightId = departFlightId
        case .return:
            flightId = returnFlightId ?? departFlightId
        }

        guard let fid = flightId else {
            print("❌ Missing flightId for leg: \(leg)")
            return
        }

        // ===============================
        // 2️⃣ LẤY RAW DATA
        // ===============================
        guard let raw = envelope.data[fid], !raw.isEmpty else {
            print("❌ No raw data for flightId: \(fid)")
            return
        }

        // ===============================
        // 3️⃣ INCLUDED CABIN BAGGAGE
        // ===============================
        let cabinHeader = ExtraServicesMapper.extractCabinHeader(from: raw)

        includedBaggageTextByLeg[leg] =
            CabinBaggageParser.displayText(from: cabinHeader)

        // ===============================
        // 4️⃣ INCLUDED KG


        // ===============================
        // 5️⃣ MAP EXTRA SERVICES (🔥 FIX CHÍNH)
        // ===============================
        let mapped = ExtraServicesMapper.map(
            envelope: envelope,
            preferBookingId: fid,   // ✅ dùng đúng ID từ revalidate
            desiredType: "Baggage"
        )

      //  extraServicesByLeg[leg] = mapped  // ✅

        // optional sync global
        if leg == .depart {
           // extraServices = mapped
            baggageServicesByLeg[leg] = mapped
        }

        // ===============================
        // 6️⃣ FLAGS
        // ===============================
        let hasExtra = !mapped.isEmpty

        if leg == .depart {
            departHasBaggage = hasExtra
        } else {
            returnHasBaggage = hasExtra
        }

        // ===============================
        // 7️⃣ DEBUG
        // ===============================
        print("""
        🔍 BAGGAGE DEBUG (FIXED)
        LEG: \(leg)
        flightId: \(fid)
        rawCount: \(raw.count)
        mappedCount: \(mapped.count)
        """)
    }
    
    
    // === Contact -> Passenger Auto-Link ===
    /// Tìm slot Adult trống theo thứ tự 1..n
    func firstEmptyAdultSlot(homeVM: HomeViewModel) -> PassengerSlot? {
        guard homeVM.adults > 0 else { return nil }
        let list = (1...homeVM.adults).map { PassengerSlot.adult($0) }
        return list.first(where: { self.entry(for: $0) == nil })
    }

    private func makeEntryFromContact(for slot: PassengerSlot) -> PassengerEntry {
        PassengerEntry(
            slot: slot,
            slotKey: key(for: slot),
            title: model.title,
            firstName: model.firstName,
            lastName: model.lastName,
            dob: self.dob,
            nationality: self.nationality,
            nationalityCode: self.nationalityCodeSelected ?? model.contactCountryCode,
            idOrPassport: self.idOrPassport,
            passportNumber: self.passportNumber,
            countryOfIssue: self.countryOfIssue,
            countryOfIssueCode: self.issueCountryCodeSelected ?? self.nationalityCodeSelected ?? model.contactCountryCode,
            expiryDate: self.expiryDate, passportIssueCountryCode: self.issueCountryCodeSelected
            ?? self.nationalityCodeSelected
            ?? model.contactCountryCode
        )
    }
    /// Lưu trực tiếp Contact thành PassengerEntry (KHÔNG gọi validatePassengerFields)
    private func saveContactAsPassengerEntry(to slot: PassengerSlot) {
        let entry = makeEntryFromContact(for: slot)
        self.passengers[slot] = entry
    }

    func applyContactToPassengerIfNeeded(homeVM: HomeViewModel) {
        guard model.useForPassenger else { return }
        if let slot = firstEmptyAdultSlot(homeVM: homeVM) {
            saveContactAsPassengerEntry(to: slot)
        } else {
            prefillPassengerFormFromContact = true
        }
    }
    /// nếu trước đó đã bật cờ prefill.
    func prefillFormIfNeededFromContact() {
        guard prefillPassengerFormFromContact else { return }
        // Dự án của bạn đang dùng chung `model` cho cả contact & passenger,
        // nên tại thời điểm này tên đã có sẵn trong `model`.
        // Nếu bạn tách 2 model riêng, map thủ công từ contact sang passenger tại đây.
        prefillPassengerFormFromContact = false
    }
    
    func setBaggageConfirmTotal(amount: Double, code: String) {
        lastBaggageConfirm = (amount, code)
    }

    func baggageConfirmTotalFormatted() -> String {
        guard let t = lastBaggageConfirm else { return "" }
        let sym = PriceUtils.symbol(for: t.code)
        return sym + PriceUtils.formatAmount(t.amount, fractionDigits: 2)
    }

    // Key helper
    func baggageKey(leg: TripLeg, paxKey: String?) -> String {
        let legKey = (leg == .depart) ? "depart" : "return"
        return "\(legKey)|\(paxKey ?? "contact")"
    }
    // 🔧 [PATCH] Danh sách pax keys (để cộng tổng tiền theo leg)
    var paxKeysAll: [String] {
        let keys = passengers.values
            .sorted(by: { $0.slotKey < $1.slotKey })
            .map { $0.slotKey }
        return keys.isEmpty ? ["contact"] : keys
    }

    // Get/Set
    func getBaggageSelection(for leg: TripLeg, paxKey: String?) -> String? {
        selectedBaggage[baggageKey(leg: leg, paxKey: paxKey)] ?? nil
    }

    
    func setBaggageSelection(for leg: TripLeg, paxKey: String?, serviceId: String?) {

        let key = baggageKey(leg: leg, paxKey: paxKey)

        if let serviceId, !serviceId.isEmpty {
            selectedBaggage[key] = serviceId
        } else {
            selectedBaggage.removeValue(forKey: key)
        }
    }

    // 🔧 [PATCH] Đếm số passenger có chọn baggage (value != nil) theo leg hiện tại
    func baggageSelectedCount(for leg: TripLeg) -> Int {
        let legKey = (leg == .depart) ? "depart" : "return"
        let prefix = "\(legKey)|"
        return selectedBaggage.filter { (k, v) in
            k.hasPrefix(prefix) && v != nil
        }.count
    }
 
    
    func totalBaggageAmountForLeg(_ leg: TripLeg) -> (amount: Double, code: String) {

        var sum: Double = 0
        var code = currencyCode

        let prefix = "\(leg == .depart ? "depart" : "return")|"

        for (key, serviceId) in selectedBaggage {

            guard key.hasPrefix(prefix),
                  let id = serviceId,
                  let svc = baggageServicesByLeg[leg]?.first(where: { $0.id == id })
            else { continue }

            sum += svc.amount
            code = svc.currencyCode
        }

        return (sum, code)
    }

    
    func totalBaggageAmount(for leg: TripLeg, paxKey: String?) -> (amount: Double, code: String) {

        var sum: Double = 0
        var code = currencyCode

        // 🔥 LẤY TẤT CẢ PAX REAL
        let paxList = paxKeysAll

        for pax in paxList {

            guard let id = getBaggageSelection(for: leg, paxKey: pax),
                  let svc = baggageServicesByLeg[leg]?.first(where: { $0.id == id })
            else { continue }

            sum += svc.amount
            code = svc.currencyCode
        }

        return (sum, code)
    }
    
    func totalBaggageAmountAllLegs() -> (amount: Double, code: String) {

        var sum: Double = 0
        var code = currencyCode

        for leg in [TripLeg.depart, TripLeg.return] {

            let t = totalBaggageAmountForLeg(leg)

            sum += t.amount
            code = t.code
        }

        return (sum, code)
    }
    
    // giống totalBaggageAmountForLeg

    func totalMealAmountForLeg(_ leg: TripLeg) -> (amount: Double, code: String) {

        var sum: Double = 0
        var code = currencyCode

        let prefix = "\(leg == .depart ? "depart" : "return")|"

        for (key, serviceId) in selectedMeals {

            guard key.hasPrefix(prefix),
                  let id = serviceId,
                  let svc = mealServicesByLeg[leg]?.first(where: { $0.id == id })
            else { continue }

            sum += svc.amount
            code = svc.currencyCode
        }

        return (sum, code)
    }
    

    
    
    func totalMealAmountAllLegs() -> (amount: Double, code: String) {

        var sum: Double = 0
        var code = currencyCode

        for leg in [TripLeg.depart, TripLeg.return] {

            let t = totalMealAmountForLeg(leg)
            sum += t.amount
            code = t.code
        }

        return (sum, code)
    }
    
    
    func mealSelectedCountAllLegs() -> Int {
        selectedMeals
            .filter { !($0.value?.isEmpty ?? true) }
            .count
    }
    
    @discardableResult
    func applyContactAndReturnSlotIfNeeded(homeVM: HomeViewModel) -> PassengerSlot? {
        guard model.useForPassenger else { return nil }

        // 1️⃣ Nếu đã có slot được gắn với contact trước đó
        if let fixedSlot = slotUsingContactForPassenger {
            // → chỉ cập nhật lại entry passenger ở đúng slot đó
            saveContactAsPassengerEntry(to: fixedSlot)
            return fixedSlot
        }
        // 2️⃣ Lần đầu: tìm adult trống
        if let slot = firstEmptyAdultSlot(homeVM: homeVM) {
            saveContactAsPassengerEntry(to: slot)
            // Lưu mapping để lần sau không nhảy sang passenger khác
            slotUsingContactForPassenger = slot
            return slot
        }

        // 3️⃣ Không còn slot trống → bật cờ prefill và chọn “slot đại diện”
        prefillPassengerFormFromContact = true

        let targetSlot: PassengerSlot
        if homeVM.adults > 0 {
            targetSlot = .adult(1)
        } else if let any = passengers.keys.sorted(by: { $0.displayLabel < $1.displayLabel }).first {
            targetSlot = any
        } else {
            targetSlot = .adult(1) // fallback
        }

        slotUsingContactForPassenger = targetSlot
        return targetSlot
    }

    
    @MainActor
    func revalidateAndCache() async -> Bool {
        guard let id = bookingId, !id.isEmpty else { return false }

        do {
            let env = try await revalidateUC.execute(bookingId: id)

            if env.success {

                guard let map = env.data?.revalidationMap else { return false }

                // ✅ SORT THEO DATE → CHUẨN 100%
                let sorted = map.sorted {
                    ($0.value.departureDateTime ?? "") <
                    ($1.value.departureDateTime ?? "")
                }

                departFlightId = sorted.first?.key
                returnFlightId = sorted.count > 1 ? sorted[1].key : nil
                // ===============================
                // ✈️ ASSIGN LEG
                // ===============================
                let depart = sorted.first?.value
                let ret    = sorted.count > 1 ? sorted[1].value : nil
                
                // ===============================
                // 🧾 REQUIRED FIELDS
                // ===============================
                let departRequired = depart?.requiredFieldsToBook ?? []
                let returnRequired = ret?.requiredFieldsToBook ?? []

                // merge 2 chiều (depart + return)
                self.requiredFields = Array(Set(departRequired + returnRequired))

                // ===============================
                // 🎒 BAGGAGE
                // ===============================
                departHasBaggage = depart?.hasBaggageExtraService ?? false
                returnHasBaggage = ret?.hasBaggageExtraService ?? false

                // ===============================
                // 🍱 MEAL
                // ===============================
                departHasMeal = depart?.hasMealExtraService ?? false
                returnHasMeal = ret?.hasMealExtraService ?? false

                // ===============================
                // 🛂 PASSPORT
                // ===============================
                revalidatePassportMandatory =
                    (depart?.passportMandatory ?? false) ||
                    (ret?.passportMandatory ?? false)

                // ===============================
                // ✅ VALID
                // ===============================
                revalidateValid =
                    (depart?.valid ?? false) &&
                    (ret?.valid ?? true)

                // ===============================
                // ⏱ TIMER
                // ===============================
                if let serverNowMs = env.currentTime,
                   let expires = env.data?.expiresInSeconds,
                   expires > 0 {

                    setupRevalidateCountdown(
                        serverNowMs: serverNowMs,
                        expiresInSeconds: expires
                    )

                } else {
                    stopCountdownTimer()
                    revalidateExpireAtMs = nil
                    remainingSeconds = 0
                }

                return true
            }

            // ❌ BUSINESS ERROR (HTTP 200)
            let dto = CommonAPIErrorDTO(
                code: env.code,
                message: env.message,
                localizedMessage: env.localizedMessage,
                success: env.success,
                traceId: env.traceId,
                currentTime: env.currentTime,
                errors: env.errors?.map {
                    .init(
                        code: $0.code,
                        message: $0.message,
                        localizedMessage: $0.localizedMessage
                    )
                }
            )

            handleCommonAPIError(dto)
            let code = dto.resolvedCode()
            let message = dto.resolvedMessage
            let (t, s) = mapBanner(for: code)
            failedBannerTitle = t
            failedBannerSubtitle = s

            bookingFailedErrors = dto.errors?.map {
                CommonAPIErrorDetails(
                    code: $0.code ?? code,
                    message: $0.message ?? message,
                    localizedMessage: $0.localizedMessage ?? message,
                    field: nil
                )
            } ?? [
                CommonAPIErrorDetails(
                    code: code,
                    message: message,
                    localizedMessage: message,
                    field: nil
                )
            ]

            lastBusinessError = bookingFailedErrors.first
            showBookingFailedPopup = true

            revalidatePassportMandatory = false
            revalidateExtraServices     = []

            toast(message)
            return false

        } catch {
            // 🔥 CHUNG LUỒNG DECODE TẤT CẢ CÁC LỖI
            var dtoForBanner: CommonAPIErrorDTO? = nil

            if case let APIError.api(dto) = error {
                dtoForBanner = dto
                handleCommonAPIError(dto)
            } else if let dto = error as? CommonAPIErrorDTO {
                dtoForBanner = dto
                handleCommonAPIError(dto)
            } else if case let APIError.custom(message) = error {
                dtoForBanner = CommonAPIErrorDTO(
                    code: nil,
                    message: message,
                    localizedMessage: message,
                    success: false,
                    traceId: nil,
                    currentTime: nil,
                    errors: nil
                )
            }

            let code    = dtoForBanner?.resolvedCode() ?? "UNKNOWN"
            let message = dtoForBanner?.resolvedMessage ?? error.localizedDescription

            let (t, s) = mapBanner(for: code)
            failedBannerTitle = t
            failedBannerSubtitle = s

            bookingFailedErrors = dtoForBanner?.errors?.map {
                CommonAPIErrorDetails(
                    code: $0.code ?? code,
                    message: $0.message ?? message,
                    localizedMessage: $0.localizedMessage ?? message,
                    field: nil
                )
            } ?? [
                CommonAPIErrorDetails(
                    code: code,
                    message: message,
                    localizedMessage: message,
                    field: nil
                )
            ]

            lastBusinessError = bookingFailedErrors.first
            showBookingFailedPopup = true

            revalidatePassportMandatory = false
            revalidateExtraServices     = []

            toast(message)
            return false
        }
    }

    
    @MainActor
    func ensureExtrasAndOpen(
        type: String,
        leg: TripLeg,
        openSheet: @escaping () -> Void
    ) async {

        guard let serviceType = ExtraServiceType(rawValue: type) else {
            print("❌ Invalid type:", type)
            return
        }

        // ✅ check theo LEG
        if hasExtraServices(type: type, leg: leg) {
            openSheet()
            return
        }

        guard let id = bookingId, !id.isEmpty else {
            toast("Booking is not ready yet. Please try again.")
            return
        }

        await fetchExtraServices(bookingId: id, type: serviceType)

        if hasExtraServices(type: type, leg: leg) {
            openSheet()
        } else {
            toast(serviceType == .baggage
                  ? "This flight has no extra baggage options."
                  : "This flight has no meal add-ons.")
        }
    }
    
    private func hasExtraServices(type: String, leg: TripLeg) -> Bool {
        switch ExtraServiceType(rawValue: type) {
        case .baggage:
            return !(baggageServicesByLeg[leg]?.isEmpty ?? true)
        case .meal:
            return !(mealServicesByLeg[leg]?.isEmpty ?? true)
        case .none:
            return false
        }
    }
   
    
    // MARK: - ✅ Passengers
    
      @Published var lastPassengerInfoResponse: PassengerInfoResponse? = nil
      @Published var savedContactFromAPI: PassengerInfoResponse.PassengerInfoData.ContactInfo? = nil
      @Published var savedPassengersFromAPI: [PassengerInfoResponse.PassengerInfoData.Passenger] = []
    
      private let passengerInfoUseCase = PassengerInfoUseCase()
    
  
    
    // MARK: - ✅ Gọi API và lưu thông tin contact + passengers
  
    
    @MainActor
    func submitPassengersAndGoToPayment() async {
        guard let bid = bookingId, !bid.isEmpty else {
            toast("Booking is not ready.")
            return
        }
        guard let body = buildPassengerInfoRequest() else { return }

        submitPassengersState = .loading

        do {
            let res = try await passengerInfoUseCase.execute(bookingId: bid, request: body)

            if res.success == false {
                // ❇️ Business error -> convert sang DTO
                let dto = CommonAPIErrorDTO(
                    code: res.code,
                    message: res.message,
                    localizedMessage: res.localizedMessage,
                    success: res.success,
                    traceId: res.traceId,
                    currentTime: res.currentTime,
                    errors: res.errors?.map {
                        CommonAPIErrorDTO.ErrorItem(
                            code: $0.code,
                            message: $0.message,
                            localizedMessage: $0.localizedMessage
                        )
                    }
                )

                handleCommonAPIError(dto)
                return
            }

            // ✅ Success
            self.lastPassengerInfoResponse = res
            self.savedContactFromAPI = res.data?.contact
            self.savedPassengersFromAPI = res.data?.passengers ?? []
            submitPassengersState = .success(
                BookingCreateData(bookingId: bid, itineraryInfos: [])
            )
            toast("Passengers saved successfully.")


        } catch {
            var dtoForBanner: CommonAPIErrorDTO? = nil

            // ✅ FIX QUAN TRỌNG NHẤT
            if case let APIError.api(dto) = error {
                
                // E1300102 / E1300103
                   if dto.code == "E1300102"
                        {

                       submitPassengersState = .idle

                       showBookingFailedPopup = false

                       showBookingStatusChangedPopup(
                           title: "Booking status changed",
                           subtitle: "Your booking status has changed. Please go back and choose another flight to continue."
                       )

                       return
                   }
                
                
                dtoForBanner = dto
                handleCommonAPIError(dto)
                return
            }
            // (optional) nếu có chỗ throw thẳng DTO
            else if let dto = error as? CommonAPIErrorDTO {
                dtoForBanner = dto
                handleCommonAPIError(dto)
                return
            }
            // fallback custom
            else if case let APIError.custom(message) = error {
                dtoForBanner = CommonAPIErrorDTO(
                    code: nil,
                    message: message,
                    localizedMessage: message,
                    success: false,
                    traceId: nil,
                    currentTime: nil,
                    errors: nil
                )
            }

            // 🔒 TỪ ĐÂY XUỐNG LUÔN AN TOÀN
            let primaryCode = dtoForBanner?.resolvedCode() ?? "UNKNOWN"
            let message     = dtoForBanner?.resolvedMessage ?? error.localizedDescription

            let (title, subtitle) = mapBanner(for: primaryCode)
            self.failedBannerTitle = title
            self.failedBannerSubtitle = subtitle

            if let errors = dtoForBanner?.errors, !errors.isEmpty {
                self.bookingFailedErrors = errors.map {
                    CommonAPIErrorDetails(
                        code: $0.code ?? primaryCode,
                        message: $0.message ?? message,
                        localizedMessage: $0.localizedMessage ?? message,
                        field: nil
                    )
                }
            } else {
                self.bookingFailedErrors = [
                    CommonAPIErrorDetails(
                        code: primaryCode,
                        message: message,
                        localizedMessage: message,
                        field: nil
                    )
                ]
            }

            self.lastBusinessError = self.bookingFailedErrors.first
            self.showBookingFailedPopup = true
            submitPassengersState = .error(message)

            toast("Submit passengers failed: \(message)")
        }
    }

    
    // NEW: Hàm xây dựng PassengerInfoRequest từ các dữ liệu hiện có trong ViewModel
    private func buildPassengerInfoRequest() -> PassengerInfoRequest? {
        // 1. Xây dựng thông tin Contact từ ViewModel (model là ContactInfoModel)
        let contact = ContactInfoRequest(
            title: normalizeTitle(model.title),
            firstName: trimmed(model.firstName),
            lastName: trimmed(model.lastName),
            email: trimmed(model.email),
            phoneNumber: trimmed(model.phoneNumber),
            countryCode: trimmed(model.contactCountryCode),
            areaCode: trimmed(model.areaCode).isEmpty ? nil : trimmed(model.areaCode),
            postalCode: trimmed(model.postalCode).isEmpty ? nil : trimmed(model.postalCode)
            
        )

        // 2. Xây dựng danh sách passengers từ ViewModel (lấy từ dictionary passengers)
        var passengersRequest: [PassengerRequest] = []
        
        // Duyệt qua các slot (adult, child, infant)
        for (slot, passengerEntry) in passengers {
            let passengerType: String
            switch slot {
            case .adult(_):
                passengerType = PassengerCode.ADT.rawValue
            case .child(_):
                passengerType = PassengerCode.CHD.rawValue
            case .infant(_):
                passengerType = PassengerCode.INF.rawValue
            }
            
            // Chuẩn hóa ngày tháng sinh và ngày hết hạn passport
           // let dobAPI = toAPIDate(passengerEntry.dob) ?? "2000-01-01" // fallback
            guard let dobAPI = toAPIDate(passengerEntry.dob) else {
                print("❌ Invalid DOB for \(passengerEntry.firstName)")
                return nil
            }  // fallback
          //  let expiryDateAPI = toAPIDate(passengerEntry.expiryDate) ?? "2027-01-01" // fallback
            let expiryDateAPI = toAPIDate(passengerEntry.expiryDate)
            
            // ✅ Lấy trực tiếp ISO từ entry, không suy luận
//            let nationalityISO = passengerEntry.nationalityCode!.isEmpty
//                  ? (nationalityCodeSelected ?? model.contactCountryCode ?? "")
//                  : passengerEntry.nationalityCode
            let nationalityISO: String? = {
                guard let code = passengerEntry.nationalityCode?
                    .trimmingCharacters(in: .whitespacesAndNewlines),
                      !code.isEmpty
                else {
                    return nil
                }

                return code
            }()


            // 🟢 FIX

            let issueISO: String? = {

                guard let code = passengerEntry.countryOfIssueCode,
                      !code.isEmpty
                else {
                    return nil
                }

                return code

            }()
    
            let passengerRequest = PassengerRequest(
                passengerType: passengerType,
                title: normalizeTitle(passengerEntry.title),
                firstName: trimmed(passengerEntry.firstName),
                lastName: trimmed(passengerEntry.lastName),
                dateOfBirth: dobAPI,  // dd/MM/yyyy
                countryCode: nationalityISO!,
                idCardPassportNo: passengerEntry.idOrPassport,
                passportNo:
                    passengerEntry.passportNumber.trimmingCharacters(
                        in: .whitespacesAndNewlines
                    ).isEmpty
                        ? nil
                        : passengerEntry.passportNumber,
                passportIssueCountryCode: issueISO,
                passportExpiryDate: expiryDateAPI,
                extraServices: buildExtraServices(for: slot) // Mảng extra services (nếu có)
            )
            
            print("---- Passenger payload ----")
            for p in passengersRequest {
                print(p.passengerType, p.firstName, p.lastName, "countryCode=", p.countryCode, "issue=", p.passportIssueCountryCode)
            }

            // Thêm vào mảng passengersRequest
            passengersRequest.append(passengerRequest)
        }
        
        // 3. Trả về PassengerInfoRequest với contact và passengers
        return PassengerInfoRequest(
            contact: contact,
            passengers: passengersRequest
        )
    }

    // NEW: Hàm xây dựng ExtraServices cho mỗi passenger (tùy theo meal, baggage)
    private func trimmed(_ value: String?) -> String {
        value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    // ✅ Thay thế hàm cũ
    private func buildExtraServices(for slot: PassengerSlot) -> [ExtraServiceRequest] {
        var out: [ExtraServiceRequest] = []
        let paxKey = key(for: slot) // "adult_1", "child_1", "infant_1"

        @inline(__always)
        func nonEmpty(_ s: String?) -> String? {
            guard let t = s?.trimmingCharacters(in: .whitespacesAndNewlines), !t.isEmpty else { return nil }
            return t
        }

        // ---- Baggage (single) ----
        // Depart
        if let itinId = itineraryIds[.outbound], !itinId.isEmpty,
           let sid = nonEmpty(getBaggageSelection(for: .depart, paxKey: paxKey)) {
            out.append(.init(itineraryId: itinId, serviceId: sid))
        }
        // Return
        if let itinId = itineraryIds[.inbound], !itinId.isEmpty,
           let sid = nonEmpty(getBaggageSelection(for: .return, paxKey: paxKey)) {
            out.append(.init(itineraryId: itinId, serviceId: sid))
        }

        // ---- Meal (multi-select) ----
        // Depart

        if let itinId = itineraryIds[.outbound], !itinId.isEmpty,
           let sid = nonEmpty(getMealSelection(for: .depart, paxKey: paxKey)) {

            out.append(.init(itineraryId: itinId, serviceId: sid))
        }
        // Return

        
        if let itinId = itineraryIds[.inbound], !itinId.isEmpty,
           let sid = nonEmpty(getMealSelection(for: .return, paxKey: paxKey)) {

            out.append(.init(itineraryId: itinId, serviceId: sid))
        }
       

        return out
    }

    // Helper function to convert "dd/MM/yyyy" -> "yyyy-MM-dd"
    func toAPIDate(_ ddMMyyyy: String) -> String? {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "dd/MM/yyyy"
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
        guard let date = inputFormatter.date(from: ddMMyyyy) else { return nil }
        
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "yyyy-MM-dd"
        outputFormatter.locale = Locale(identifier: "en_US_POSIX")
        return outputFormatter.string(from: date)
    }

    // Xóa dấu chấm và giới hạn vào các title hợp lệ
    func normalizeTitle(_ raw: String) -> String {
        let t = raw.trimmingCharacters(in: .whitespacesAndNewlines)
                   .replacingOccurrences(of: ".", with: "")
        let allowed = ["Mr","Mrs","Ms","Mstr","Miss"]
        return allowed.contains(t) ? t : "Mr"
    }

  
    // Lấy ISO-2 cho nationality của 1 passenger entry
    func preferAlpha2ForNationality(_ p: PassengerEntry) -> String {
        if let c = p.nationalityCode, !c.isEmpty { return c.uppercased() }
        return "" // bắt buộc set bằng picker -> tránh suy diễn
    }

    // Lấy ISO-2 cho issue country của 1 passenger entry
    func preferAlpha2ForIssueCountry(_ p: PassengerEntry) -> String {
        if let c = p.countryOfIssueCode, !c.isEmpty { return c.uppercased() }
        if let c2 = p.passportIssueCountryCode, !c2.isEmpty { return c2.uppercased() } // nếu bạn còn dùng
        return ""
    }
    
    // PassengerInfoViewModel.swift (thêm vào class)
    @Published var lastBusinessError: CommonAPIErrorDetails? = nil
    @Published var showBookingFailedPopup: Bool = false
    @Published var showPriceDetailsFailedPopup: Bool = false
    // Bộ mã cần show popup “Flight booking failed”
    private let bookingFailedCodes: Set<String> = ["E1300221", "E1300212", "E1300211","E1300201"]
    
    var isWhitelistedBusinessError: Bool {
        if let c = lastBusinessError?.code { return bookingFailedCodes.contains(c) }
        return false
    }

    private func firstError(from res: PassengerInfoResponse) -> CommonAPIErrorDetails? {
        return res.errors?.first
    }
    // 🟢 ADD: lưu toàn bộ lỗi để hiển thị trên popup
    @Published var bookingFailedErrors: [CommonAPIErrorDetails] = []
    @Published var failedBannerTitle: String? = nil                                  // ⬅️ NEW
    @Published var failedBannerSubtitle: String? = nil
    // 🟢 ADD: helper gom lỗi từ response (kể cả khi errors rỗng -> synthesize từ top-level)
    private func extractErrors(from res: PassengerInfoResponse) -> [CommonAPIErrorDetails] {
        var out = res.errors ?? []
        // nếu rỗng, synthesize từ code/message top-level
        if out.isEmpty {
            let top = CommonAPIErrorDetails(
                code: res.code ?? "UNKNOWN",
                message: res.message ?? "Unknown error",
                localizedMessage: res.localizedMessage ?? res.message ?? "Unknown error",
                field: ""
            )
            out = [top]
        }
        for error in out {
               print("ERROR CODE \(error.code)")
           }
        
        return out
    }


    private func pickPrimaryCode(from dto: CommonAPIErrorDTO) -> String {
        let bannerCodes: Set<String> = [
            "E1300106",
            "E0100104",
            "E0100105"
        ]

        if let errors = dto.errors {
            for e in errors {
                if let c = e.code, bannerCodes.contains(c) {
                    return c
                }
            }
        }

        return dto.code ?? "UNKNOWN"
    }

    // Map mã -> (title, subtitle)
    
    private func mapBanner(for rawCode: String?) -> (String, String) {
        let c = rawCode?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased() ?? ""
        
        print("Error code: \(c.isEmpty ? "nil" : c)")

        switch c {
        case "E1300221":
            return ("Flight booking failed",
                    "Unable to confirm your booking for this flight.\nPlease select another flight.")
        case "E1300211", "E1300201":
            return ("Cannot revalidate flight",
                    "We’re sorry, this flight is no longer available.\nPlease select another flight.")
        case "E1300203":
            return ("Cannot book flight",
                    "Booking couldn’t be completed for this flight.\nPlease choose another flight and try again.")
       
        case "E1300212":
            return ("The flight you chose has sild out",
                    "Don't worry! There are still other flight to choose from.")
        case "E1300103":
            return ("Booking Already Ticketed",
                    "Your booking has already been paid and ticketed. Please close this tab and continue on the updated page.")
        case "E1200204":
            return ("Your search has expired",
                    "Your selected fares may no longer be valid due to inactivity. Please refresh to get the latest fares..")
        default:
            return ("Unidentified error",
                    "We’re sorry, this flight cannot be processed right now. Please search again to continue.")
        }
    }
    
    
    @MainActor
    private func handleCommonAPIError(_ dto: CommonAPIErrorDTO) {

        let primaryCode = dto.resolvedCode()
        let message     = dto.resolvedMessage

        // ================================
        // 🔥 CASE 1: PASSENGER INFO
        // E1300106 – fee changed
        // ================================
        if primaryCode == "E1300106" {
            Task { @MainActor in
                await self.checkFeeChangedAndPrepareSheet(
                    context: .passengerInfo,
                    fallbackCode: primaryCode
                )
            }

            self.submitPassengersState = .error(message)
            toast(message)
            return   // ⛔️ CỰC KỲ QUAN TRỌNG
        }

        // ================================
        // 🔥 CASE 2: CHECKOUT
        // E1400201 – fee changed
        // ================================
        if primaryCode == "E1400201" {
            Task { @MainActor in
                await self.checkFeeChangedAndPrepareSheet(
                    context: .checkout,
                    fallbackCode: primaryCode
                )
            }

            toast(message)
            return   // ⛔️ KHÔNG RƠI XUỐNG POPUP
        }
        
        // ================================
        // 🔥 CASE 3: PAYMENT IN PROGRESS
        // E1300108
        // ================================
        if primaryCode == "E1300108" {

            showPaymentInfoPopup(
                title: "Payment in progress",
                subtitle: "A payment is currently being processed for this booking. Please wait for the current payment to complete."
            )

            return
        }
        
        // ================================
        // 🔥 CASE 4: BOOKING STATUS CHANGED
        // E1300102 / E1300103
        // ================================
        if primaryCode == "E1300102"
            || primaryCode == "E1300103" {
            submitPassengersState = .idle

            showBookingFailedPopup = false

            showBookingStatusChangedPopup(
                title: "Booking status changed",
                subtitle: "Your booking status has changed. Please go back and choose another flight to continue."
            )

            return
        }
        

        // ================================
        // 🔁 DEFAULT ERROR FLOW
        // ================================
        let (title, subtitle) = mapBanner(for: primaryCode)
        failedBannerTitle = title
        failedBannerSubtitle = subtitle

        let list: [CommonAPIErrorDetails]
        if let errors = dto.errors, !errors.isEmpty {
            list = errors.map {
                CommonAPIErrorDetails(
                    code: $0.code ?? primaryCode,
                    message: $0.message ?? message,
                    localizedMessage: $0.localizedMessage ?? message,
                    field: nil
                )
            }
        } else {
            list = [
                CommonAPIErrorDetails(
                    code: primaryCode,
                    message: message,
                    localizedMessage: message,
                    field: nil
                )
            ]
        }

        bookingFailedErrors = list
        lastBusinessError = list.first
        showBookingFailedPopup = true

        toast(message)
    }

    
    private var recalcFeeUC: PostRecalculateFeeUseCase { PostRecalculateFeeUseCase() }

    @MainActor
    func recalcBookingFee() async {
        guard let bid = bookingId, !bid.isEmpty else {
            toast("Booking is not ready.")
            return
        }
        
        do {
            let env = try await recalcFeeUC.execute(bookingId: bid)

            // Kiểm tra thành công và áp dụng dữ liệu
            if env.success, let data = env.data {
                // Gọi method để cập nhật các thông tin giá
               applyPriceEnvelope(env)

                // Cập nhật thông tin bổ sung từ data vào các trường cần thiết
                lastPriceEnvelope = env
                lastPriceAt       = env.currentTime
                lastPriceTraceId  = env.traceId

                // Cập nhật các thông tin liên quan đến add-ons (baggage, meal)
                lastBaggageSelectedCount = data.baggageQuantity
                lastMealSelectedCount    = data.mealQuantity
                setBaggageConfirmTotal(amount: data.baggageTotalAmount, code: data.currencyCode)
                setMealConfirmTotal(amount: data.mealTotalAmount,    code: data.currencyCode)
                print("SET TOTAL EXTRA CHOOSE")

                // Đồng bộ các trường cần thiết
                serviceFee   = data.serviceFee
                currencyCode = data.currencyCode
            } else {
                toast("Error: Invalid data received from API.")
            }

        } catch {
            // Lỗi hệ thống hoặc API không thành công
            toast("Recalculate fee failed: \(error.localizedDescription)")
        }
    }

    // ✅ PAYMENT CHECKOUT STATE -- START
    public enum PaymentCheckoutState: Equatable {
        case idle, loading
        case success(PaymentCheckoutData)
        case error(String)
    }
    // PassengerInfoViewModel.swift (thêm vào class PassengerInfoViewModel)
     @Published public var paymentCheckoutState: PaymentCheckoutState = .idle
     @Published public var lastPaymentEnvelope: PaymentCheckoutEnvelope? = nil
     @Published public var lastPaymentId: String? = nil // To check payment status later
     @Published public var lastPaymentApprovalURL: URL? = nil
     @Published public var lastPaymentExpiredAt: Date? = nil
     @Published public var showPayPalSheet: Bool = false
     @Published var showPaymentWebView = false
     @Published var paymentURL: URL?
     @Published public var showPaymentFailedPopup: Bool = false
     @Published public var paymentFailedErrors: [PaymentAPIErrorDetails] = []
     @Published public var paymentFailedBannerTitle: String? = nil
     @Published public var paymentFailedBannerSubtitle: String? = nil
    
    // ✅ NEW: lưu thời gian sống của session từ API (giây)
     @Published public var paymentExpiresInSeconds: Int? = nil
    // ✅ NEW: để View bind hiển thị countdown nếu muốn
     @Published public var paymentRemainingSeconds: Int = 0
    // ✅ SHOW LOADING KHI ĐANG CHECK PAYMENT
    @Published var isCheckingPaymentStatus: Bool = false
    @Published var paymentCheckingMessage: String = "Confirming your payment..."
    //Payment
    @Published var showAcledaSheet = false

    @Published var acledaHTML: String?

    private let checkoutPaymentUC = CheckoutPaymentUseCase()
    private let cancelPaymentUC = CancelPaymentUseCase()
    private let syncPaymentUC = SyncPaymentUseCase()

     // Predefined failed error codes
     private let paymentFailedCodes: Set<String> = ["E1400209"] // Can be expanded
    //PAYMET INFO SHEET AND NOTICE:
    @Published var showPaymentInfoSheet = false
    @Published var paymentInfoTitle = ""
    @Published var paymentInfoSubtitle = ""
    
    @Published var showPaymentNoticeSheet = false
    @Published var paymentNoticeTitle = ""
    @Published var paymentNoticeSubtitle = ""
    
    @Published var showBookingStatusChangedSheet = false
    @Published var bookingStatusChangedTitle = ""
    @Published var bookingStatusChangedSubtitle = ""
    
    @Published var showPaymentOrderInvalidSheet = false
    @Published var showPaymentCreationFailedSheet = false
    
    @Published var selectedPaymentGateway: PaymentGateway = .acleda
    

     private lazy var iso8601FracForPayment: ISO8601DateFormatter = {
         let formatter = ISO8601DateFormatter()
         formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
         return formatter
     }()
     
     // MARK: - Helper Methods

     // Convert ISO8601 string to Date (for expiredAt)
     private func parseISOForPayment(_ s: String) -> Date? {
         if let date = iso8601FracForPayment.date(from: s) { return date }
         let formatter = ISO8601DateFormatter()
         formatter.formatOptions = [.withInternetDateTime]
         return formatter.date(from: s)
     }
    
    // Khi nhận được PaymentCheckoutData:
//     func handleCheckoutData(_ data: PaymentCheckoutData) {
//         self.paymentExpiresInSeconds = data.expiresInSeconds
//         self.paymentRemainingSeconds = data.expiresInSeconds  // ✅ trigger onChange
//     }
    func handleCheckoutData(_ data: PaymentCheckoutData) {
        let seconds = data.expiresInSeconds ?? 0

        self.paymentExpiresInSeconds = seconds
        self.paymentRemainingSeconds = seconds
    }

     // Validate the approval URL for PayPal
//     private func isApprovalURLValid(now: Date = Date()) -> Bool {
//         guard let url = lastPaymentApprovalURL, let expiredAt = lastPaymentExpiredAt else { return false }
//         guard url.absoluteString.lowercased().contains("paypal") else { return false }
//         return now < expiredAt
//     }
    private func isApprovalURLValid(now: Date = Date()) -> Bool {

        guard let url = lastPaymentApprovalURL,
              let expiredAt = lastPaymentExpiredAt else {
            return false
        }

        guard !url.absoluteString.isEmpty else {
            return false
        }

        return now < expiredAt
    }

     // Map error codes to banners
     private func mapPaymentBanner(for code: String?) -> (String, String) {
         switch code {
         case "E1400209": // Order expired
             return ("Payment time expired",
                     "Your payment session has expired for security reasons. Please select your flight again to complete your purchase. The seat availability and fare may have changed.")
         default:
             return ("Billing error",
                     "We’re sorry, your payment cannot be processed right now. Please try again or reselect your flight.")
         }
     }

     // Extract the "primary" error code for the banner
     private func pickPaymentPrimaryCode(from env: PaymentCheckoutEnvelope) -> String? {
         if let hit = (env.errors ?? []).first(where: { paymentFailedCodes.contains($0.code) })?.code {
             return hit
         }
         if let code = env.code, !code.isEmpty { return code }
         if let firstErrorCode = env.errors?.first?.code, !firstErrorCode.isEmpty {
             return firstErrorCode
         }
         return nil
     }

     // Prepare the error details for popup display
     private func extractPaymentErrors(from env: PaymentCheckoutEnvelope) -> [PaymentAPIErrorDetails] {
         var errors = env.errors ?? []
         if errors.isEmpty {
             let topError = PaymentAPIErrorDetails(
                 code: env.code ?? "UNKNOWN",
                 message: env.message ?? "Unknown error",
                 localizedMessage: env.localizedMessage ?? env.message ?? "Unknown error",
                 field: nil
             )
             errors = [topError]
         }
         return errors
     }

     // MARK: - API Calls

     // Call API to get checkout approval URL
     @MainActor
     public func prefetchCheckoutApprovalURL() async {
       
             guard let bookingId = bookingId, !bookingId.isEmpty else { return }

             paymentCheckoutState = .loading

             do {
                 let env = try await checkoutPaymentUC.execute(
                     bookingId: bookingId,
                     gateway: selectedPaymentGateway
                 )
                 self.lastPaymentEnvelope = env

                 // =====================================================
                 // 1️⃣ ƯU TIÊN CAO NHẤT: FARE CHANGED (E1400201)
                 // =====================================================
                 let isFareChanged =
                     env.code == "E1400201"
                     || env.errors?.contains(where: { $0.code == "E1400201" }) == true

                 if isFareChanged {
                     isHandlingFareChange = true
                     Task { @MainActor in
                         await self.checkFeeChangedAndPrepareSheet(
                             context: .checkout,
                             fallbackCode: "E1400201"
                         )
                     }
                     
                     print("ERROR E1400201!!")
                     
                     paymentCheckoutState = .idle
                     showPaymentFailedPopup = false
                     return
                 }

                 // =====================================================
                 // 2️⃣ SUCCESS → OPEN PAYPAL
                 // =====================================================
                 if env.success,
                    let data = env.data {


                     self.lastPaymentId = data.paymentId ?? ""

                     if let expiredAt = data.expiredAt {
                         self.lastPaymentExpiredAt = parseISOForPayment(expiredAt)
                     }

                     let seconds = data.expiresInSeconds ?? 0

                     self.paymentExpiresInSeconds = seconds
                     self.paymentRemainingSeconds = seconds
                     // MARK: - NEW

                     var paymentURL: URL?

                     switch data.paymentGateway {

                     case .paypal:
                         if let value = data.approvalUrl,
                            !value.isEmpty {
                             paymentURL = URL(string: value)
                         }

                     case .acleda:
                         
                         let bookingId = bookingId

                          print("🔥 BOOKING ID =", bookingId)

                          let html = AcledaHTMLBuilder.build(
                              data: data,
                              bookingId: bookingId
                          )

                          self.acledaHTML = html

                          DispatchQueue.main.async {
                              self.showAcledaSheet = true
                          }

                          paymentCheckoutState = .success(data)
                          return
                         
                         
                     case .acledaDeeplink:

                         let bookingId = bookingId

                         let html = AcledaHTMLBuilder.build(
                             data: data,
                             bookingId: bookingId
                         )

                         self.acledaHTML = html

                         DispatchQueue.main.async {
                             self.showAcledaSheet = true
                         }

                         paymentCheckoutState = .success(data)
                         return
                         
                   
                     case .payWay:
                         if let value = data.checkoutUrl,
                            !value.isEmpty {
                             paymentURL = URL(string: value)
                         }

                     case .stripe:
                         // xử lý riêng bằng clientSecret
                         break

                     case .none:
                         break
                     }

                     guard let url = paymentURL else {

                         paymentCheckoutState = .error(
                             "Payment URL missing for gateway \(data.gateway ?? "Unknown")"
                         )

                         showPaymentFailedPopup = true
                         return
                     }
                     
                     self.lastPaymentApprovalURL = url
                     self.paymentURL = url
                     self.showPaymentWebView = true
                     paymentCheckoutState = .success(data)
                     return
                 }
                 let code = pickPaymentPrimaryCode(from: env)
                 // CASE : E1400108 || E1400208
                 if let notice = mapPaymentNoticeBanner(for: code) {

                     paymentCheckoutState = .idle

                     showPaymentFailedPopup = false
                     showPaymentInfoSheet = false

                     showPaymentNoticePopup(
                         title: notice.0,
                         subtitle: notice.1
                     )

                     return
                 }
                 // CASE : E1400109
                 if let info = mapPaymentInfoBanner(for: code) {

                     paymentCheckoutState = .idle

                     showPaymentFailedPopup = false

                     showPaymentInfoPopup(
                         title: info.0,
                         subtitle: info.1
                     )

                     return
                 }
                 // CASE : E1400207
                 if code == "E1400207" {

                     paymentCheckoutState = .idle

                     showPaymentFailedPopup = false
                     showPaymentInfoSheet = false
                     showPaymentNoticeSheet = false

                     showPaymentOrderInvalidSheet = true

                     return
                 }
                 
                 if code == "E1400105" {

                     paymentCheckoutState = .idle

                     showPaymentFailedPopup = false
                     showPaymentInfoSheet = false
                     showPaymentNoticeSheet = false

                     showPaymentCreationFailedSheet = true

                     return
                 }

                 // =====================================================
                 // 3️⃣ PAYMENT FAILED (KHÔNG BAO GỒM E1400201)
                 // =====================================================
               //  let code = pickPaymentPrimaryCode(from: env)

                 let (title, subtitle) = mapPaymentBanner(for: code)
                 self.paymentFailedBannerTitle = title
                 self.paymentFailedBannerSubtitle = subtitle
                 self.paymentFailedErrors = extractPaymentErrors(from: env)
                 self.showPaymentFailedPopup = true

                 let errorMessage = env.localizedMessage ?? env.message ?? "Payment checkout failed."
                 paymentCheckoutState = .error(errorMessage)
                 toast(errorMessage)
                 print(" PAYMENT FAILED")

             } catch {
                 
                 // =====================================================
                 // BUSINESS ERROR
                 // =====================================================
                 if case let APIError.api(dto) = error {

                     // E1400201 - Fare changed
                     if dto.code == "E1400201" {

                         print("🟡 Catch E1400201 from 400 response")

                         isHandlingFareChange = true

                         showPaymentFailedPopup = false
                         paymentFailedErrors = []

                         await checkFeeChangedAndPrepareSheet(
                             context: .checkout,
                             fallbackCode: "E1400201"
                         )

                         paymentCheckoutState = .idle
                         return
                     }

                     // E1400209 - Payment in progress
                     if dto.code == "E1400109" {

                         print("🟡 Catch E1400109")

                         paymentCheckoutState = .idle

                         showPaymentFailedPopup = false

                         showPaymentInfoPopup(
                             title: "Payment in progress",
                             subtitle: "A payment is currently being processed for this booking. Please wait for the current payment to complete."
                         )

                         return
                     }
                     // E1400108 - E1400208
                     
                     if dto.code == "E1400108" ||
                           dto.code == "E1400208" {

                            paymentCheckoutState = .idle

                            showPaymentNoticePopup(
                                title: "Booking already ticketed",
                                subtitle: "Your booking has already been paid and ticketed. Please close this tab and continue on the updated page."
                            )

                            return
                        }
                     
                     // E1400207 - Order not valid
                     if dto.code == "E1400207" {

                         paymentCheckoutState = .idle

                         showPaymentFailedPopup = false
                         showPaymentInfoSheet = false
                         showPaymentNoticeSheet = false

                         showPaymentOrderInvalidSheet = true

                         return
                     }
                     
                     if dto.code == "E1400105" {

                         paymentCheckoutState = .idle

                         showPaymentFailedPopup = false
                         showPaymentInfoSheet = false
                         showPaymentNoticeSheet = false

                         showPaymentCreationFailedSheet = true

                         return
                     }
                     
                     
                     
                 }

                 // =====================================================
                 // NETWORK / SYSTEM ERROR
                 // =====================================================
                 self.paymentFailedBannerTitle = "Billing error"

                 self.paymentFailedBannerSubtitle =
                     "We’re sorry, your payment cannot be processed right now. Please try again."

                 self.paymentFailedErrors = [
                     PaymentAPIErrorDetails(
                         code: "NETWORK",
                         message: error.localizedDescription,
                         localizedMessage: error.localizedDescription,
                         field: nil
                     )
                 ]

                 self.showPaymentFailedPopup = true

                 paymentCheckoutState = .error(error.localizedDescription)

                 toast("Payment checkout error: \(error.localizedDescription)")
             }
        
     }
    
    @MainActor
    public func ensureCheckoutAndOpenPayment() async {
        guard paymentCheckoutState != .loading else { return }
        
        paymentCheckoutState = .loading
        await prefetchCheckoutApprovalURL()
      
        if showAcledaSheet {
            return
        }

//        if isApprovalURLValid() {
//            showPayPalSheet = true
//        }
        // 🔥 CHECK LẠI SAU API
        guard isHandlingFareChange == false else {
            
            paymentCheckoutState = .idle
            return
        }
       // print("showPayPalSheet before =", showPayPalSheet)
        print("url =", lastPaymentApprovalURL?.absoluteString ?? "nil")
        print("expired =", lastPaymentExpiredAt as Any)

        if isApprovalURLValid() {
            print("OPEN ASWebAuthenticationSession")
           // showPayPalSheet = true
            paymentCheckoutState = .idle

                  // trigger .onChange
                  let url = lastPaymentApprovalURL
                  lastPaymentApprovalURL = nil
                  lastPaymentApprovalURL = url
          //  self.paymentURL = url
            self.showPaymentWebView = true
            
        } else {
            print("NOT OPEN SHEET")
            paymentCheckoutState = .idle
        }
    }
    
    // DELETE AND CANCEL PAYMENT:
//    @MainActor
//    func cancelCurrentPayment() async {
//
//        guard let paymentId = lastPaymentId,
//              !paymentId.isEmpty
//        else {
//            print("❌ paymentId missing")
//            return
//        }
//
//        do {
//
//            let result = try await cancelPaymentUC.execute(
//                paymentId: paymentId
//            )
//
//            print("🔥 CANCEL RESULT =", result.success)
//
//        } catch {
//
//            print("❌ CANCEL PAYMENT ERROR")
//            print(error.localizedDescription)
//        }
//    }
    
//    @MainActor
//    func openAcledaDeepLink(_ url: URL) {
//     print("OPEN DEEP LINK")
//        UIApplication.shared.open(url) { success in
//
//            if success {
//
//                self.isCheckingPaymentStatus = true
//
//                Task {
//
//                    await self.watchPaymentStatusUntilExpiredAndConfirm()
//                }
//
//            } else {
//
//                self.showPaymentFailedPopup = true
//            }
//        }
//    }
    
    
    @MainActor
    func cancelCurrentPayment() async {

        guard let paymentId = lastPaymentId,
              !paymentId.isEmpty
        else {
            print("❌ paymentId missing")
            return
        }

        do {

            let result = try await syncPaymentUC.execute(
                paymentId: paymentId
            )

            print("🔥 SYNC PAYMENT RESULT =", result.success)
            print("🔥 PAYMENT STATUS =", result.data ?? "")

        } catch {

            print("❌ SYNC PAYMENT ERROR")
            print(error.localizedDescription)
        }
    }
    
    // SHOW POPUP INFO SHEET PAYMENT:
    @MainActor
    func showPaymentInfoPopup(
        title: String,
        subtitle: String
    ) {

        paymentInfoTitle = title
        paymentInfoSubtitle = subtitle
        showPaymentInfoSheet = true
    }
    
    @MainActor
    func showPaymentNoticePopup(
        title: String,
        subtitle: String
    ) {
        paymentNoticeTitle = title
        paymentNoticeSubtitle = subtitle
        showPaymentNoticeSheet = true
    }
    
    @MainActor
    func showBookingStatusChangedPopup(
        title: String,
        subtitle: String
    ) {
        bookingStatusChangedTitle = title
        bookingStatusChangedSubtitle = subtitle
        showBookingStatusChangedSheet = true
    }
    
    
    func mapPaymentNoticeBanner(
        for code: String?
    ) -> (String, String)? {

        switch code {

        case "E1400108",
             "E1400208":

            return (
                "Booking already ticketed",
                "Your booking has already been paid and ticketed. Please close this tab and continue on the updated page."
            )

        default:
            return nil
        }
    }
    
    
    func mapPaymentInfoBanner(
        for code: String?
    ) -> (String, String)? {

        switch code {

        case "E1400109":
            return (
                "Payment in progress",
                "A payment is currently being processed for this booking. Please wait for the current payment to complete."
            )

        default:
            return nil
        }
    }
    

    @Published var paymentStatusMessage: String = ""  // Message to display
    private let paymentStatusUseCase = PaymentStatusUseCase()
 
    // ✅ để đảm bảo update UI trên main
    @MainActor
    func fetchPaymentStatus() async {
        guard let pid = lastPaymentId, !pid.isEmpty else {
            paymentStatusMessage = "Missing payment ID."
            return
        }
        do {
            let message = try await paymentStatusUseCase.execute(paymentId: pid)
            self.paymentStatusMessage = message  // Update the message to be shown
        } catch {
            self.paymentStatusMessage = "Error fetching payment status: \(error.localizedDescription)"
        }
    }
   
    @MainActor
    func watchPaymentStatusUntilExpiredAndConfirm() async {
        guard let pid = lastPaymentId, !pid.isEmpty else {
            toast("Payment is not ready.")
            return
        }
        guard let totalSeconds = paymentExpiresInSeconds, totalSeconds > 0 else {
            toast("Payment session has expired.")
            showPaymentExpiredPopup()
            return
        }

      //  isCheckingPaymentStatus = true
        paymentCheckingMessage = "We’re confirming your payment.\nPlease wait a moment..."
        defer { isCheckingPaymentStatus = false }

        let stepSeconds = 3
        var remaining = totalSeconds
        paymentRemainingSeconds = remaining
        
        var unpaidCount = 0   // ✅ NEW

        while remaining > 0 {
            await fetchPaymentStatus()

            let status = paymentStatusMessage.uppercased()
            print("[Payment] status =", status)

            // 1) PAID
            if status == "PAID" {
                print("[Payment] status is PAID -> calling confirmBooking()")
                await confirmBooking()
                return
            }

            // 2) FAILED (FAILED / CANCELED / EXPIRED từ UseCase đã map về "FAILED")
            if status == "FAILED" {
                print("[Payment] status is FAILED -> show PaymentFailedSheet")
                self.paymentCheckoutState = .error("Payment failed.")
                self.showPaymentFailedPopup = true      // ✅ chỉ chỗ này được phép bật popup
                return
            }
            
            // 3️⃣ UNPAID (NEW)
                   if status == "UNPAID" {
                       unpaidCount += 1
                       print("[Payment] UNPAID count =", unpaidCount)

                       if unpaidCount >= 6 {
                           print("[Payment] UNPAID 3 times -> stop checking & dismiss popup")
                           dismissPaymentPopup()
                           return
                       }
                   } else {
                       unpaidCount = 0
                   }
            

            // tiếp tục poll
            do {
                try await Task.sleep(nanoseconds: UInt64(stepSeconds) * 1_000_000_000)
            } catch {
                return
            }

            remaining -= stepSeconds
            if remaining < 0 { remaining = 0 }
            paymentRemainingSeconds = remaining
        }

        // 3) Hết giờ mà vẫn chưa PAID/FAILED -> coi là expired
        showPaymentExpiredPopup()
    }
    
    func dismissPaymentPopup() {
        isCheckingPaymentStatus = false
        showPayPalSheet = false
       // showPaymentWebView = false
       // paymentURL = nil
    }

    // ✅ NEW: show popup Payment time expired (FlightBookingFailedSheet)
    @MainActor
    private func showPaymentExpiredPopup() {
        // Reuse text từ mapPaymentBanner(E1400209) nếu muốn:
        let (title, subtitle) = mapPaymentBanner(for: "E1400209")
        self.paymentFailedBannerTitle = title
        self.paymentFailedBannerSubtitle = subtitle
        
        // Tạo 1 error giả để FlightBookingFailedSheet hiển thị list nếu cần
        let err = PaymentAPIErrorDetails(
            code: "E1400209",
            message: "Payment session expired.",
            localizedMessage: "Payment session expired.",
            field: nil
        )
        self.paymentFailedErrors = [err]
        self.showPaymentFailedPopup = true

        // Cập nhật state
        self.paymentCheckoutState = .error("Payment time expired.")
    }

    // ✅ NEW: Poll status tới khi PAID hoặc hết hạn END
    
    //✅ Check Fee Changed
    @Published var confirmBookingState: ConfirmBookingState = .idle
    @Published var confirmedBookingInfo: ConfirmBookingData? = nil
    
    private func formatMoney(_ amount: Double, currency: String) -> String {
        let sym = PriceUtils.symbol(for: currency)
        let val = PriceUtils.formatAmount(amount, fractionDigits: 2)
        return sym + val
    }
    
    // MARK: - Fare changed / PriceUpdatedSheet

    enum FareChangeContext {
        case passengerInfo   // E1300106: submit passenger info
        case checkout        // E1400201: initiate payment checkout
    }

    @Published var showPriceUpdatedSheet: Bool = false
    @Published var priceUpdatedPreviousText: String = ""
    @Published var priceUpdatedNewText: String = ""
    @Published var priceUpdatedDiffText: String = ""
    @Published var lastFareChangeContext: FareChangeContext? = nil
    
    @Published var bookingconfirmTitle: String = ""
    private let confirmBookingUC = ConfirmBookingUseCase()
    
      // Trạng thái của việc xác nhận booking
      enum ConfirmBookingState: Equatable {
          case idle, loading
          case success(ConfirmBookingData)
          case error(String)
      }

    @MainActor
    func confirmBooking() async {
        guard let bookingId = bookingId, !bookingId.isEmpty else {
            confirmBookingState = .error("Booking ID is missing.")
            return
        }

        confirmBookingState = .loading

        do {
            let envelope = try await confirmBookingUC.execute(bookingId: bookingId)
            print("[Confirm] envelope.success =", envelope.success, "message =", envelope.message ?? "nil")

            if envelope.success, let data = envelope.data {
                print("[Confirm] success, data =", data)
                confirmedBookingInfo = data
                confirmBookingState = .success(data)
            
            } else {
                let msg = envelope.message ?? "Unknown error."
                confirmBookingState = .error(msg)
                print("[Confirm] failed with message:", msg)
            }
        } catch {
            confirmBookingState = .error(error.localizedDescription)
        }
    }
    
    //✅ MARK: - Check Fee Changed

    @Published var lastCheckFeeResponse: CheckFeeChangedResponse? = nil
    @Published var feeChanged: Bool = false
    @Published var feeChangedOldAmount: Double = 0
    @Published var feeChangedNewAmount: Double = 0
    @Published var feeChangedCurrency: String = "USD"
    @Published var feeChangedDiff: Double = 0

    private let checkFeeChangedUC = CheckFeeChangedUseCase()
  
   
    @MainActor
    func checkFeeChangedAndPrepareSheet(
        context: FareChangeContext,
        fallbackCode: String? = nil
    ) async {
        guard let bid = bookingId, !bid.isEmpty else {
            toast("Booking is not ready.")
            return
        }
        
        // 🔥 START LOADING
           isCheckingFeeChanged = true
           defer { isCheckingFeeChanged = false }

        // 🔥 FIX DUY NHẤT: E1400201 → KHÔNG TRUYỀN BODY
        let body: PriceDetailsRequest =
            fallbackCode == "E1400201"
            ? PriceDetailsRequest(extraServices: [])
            : buildPriceDetailsRequestBody()

        do {
            let res = try await checkFeeChangedUC.execute(
                bookingId: bid,
                body: body
            )

            self.lastCheckFeeResponse = res

            if res.success {
                guard let d = res.data else {
                    toast("Fee status not available.")
                    return
                }

                self.feeChanged          = d.changed
                self.feeChangedOldAmount = d.oldAmount
                self.feeChangedNewAmount = d.newAmount
                self.feeChangedCurrency  = d.currencyCode
                self.feeChangedDiff      = d.changedAmount

                guard d.changed else {
                    // ❗️fallback banner (GIỮ NGUYÊN)
                    let (t, s) = mapBanner(for: fallbackCode)
                    self.failedBannerTitle = t
                    self.failedBannerSubtitle = s
                    self.bookingFailedErrors = []
                    self.lastBusinessError = nil
                    self.showBookingFailedPopup = true
                    return
                }

                // ✅ Map sang PriceUpdatedSheet (GIỮ NGUYÊN)
                let curr    = d.currencyCode
                let oldStr  = formatMoney(d.oldAmount, currency: curr)
                let newStr  = formatMoney(d.newAmount, currency: curr)
                let diff    = d.newAmount - d.oldAmount
                let sign    = diff >= 0 ? "+" : "−"
                let diffStr = formatMoney(abs(diff), currency: curr)

                self.priceUpdatedPreviousText = oldStr
                self.priceUpdatedNewText      = newStr
                self.priceUpdatedDiffText     = "\(sign)\(diffStr)"
                self.lastFareChangeContext    = context
                self.showPriceUpdatedSheet    = true

            } else {
                // ❗️GIỮ NGUYÊN TOÀN BỘ business error flow
                let dto = CommonAPIErrorDTO(
                    code: res.code,
                    message: res.message,
                    localizedMessage: res.localizedMessage,
                    success: res.success,
                    traceId: res.traceId,
                    currentTime: res.currentTime,
                    errors: res.errors?.map {
                        CommonAPIErrorDTO.ErrorItem(
                            code: $0.code,
                            message: $0.message,
                            localizedMessage: $0.localizedMessage
                        )
                    }
                )

                handleCommonAPIError(dto)

                let code    = dto.resolvedCode()
                let message = dto.resolvedMessage
                let (t, s)  = mapBanner(for: code)

                self.failedBannerTitle = t
                self.failedBannerSubtitle = s
                self.lastBusinessError = dto.errors?.first.map {
                    CommonAPIErrorDetails(
                        code: $0.code ?? code,
                        message: $0.message ?? message,
                        localizedMessage: $0.localizedMessage ?? message,
                        field: nil
                    )

                }
                self.showBookingFailedPopup = true
                toast(message)
            }

        } catch {
            // ❗️GIỮ NGUYÊN catch
            toast("Check fee failed: \(error.localizedDescription)")
        }
    }

}

// MARK: - Pre-submit validation for PassengerInformationView
extension PassengerInfoViewModel {

    enum PreNextValidationResult {
        case ok
        case missingContactAndPassengers
        case missingContact
        case missingPassengers
    }

    func validateBeforeNext() -> PreNextValidationResult {
        // Contact: dựa vào flag đã có sẵn
        let hasContact = isContactSaved
        // Passenger: đơn giản check dictionary đã có entry nào chưa
        // (vì saveCurrentForm(to:) chỉ save khi validate OK)
        let hasPassenger = !passengers.isEmpty

        switch (hasContact, hasPassenger) {
        case (false, false):
            return .missingContactAndPassengers
        case (false, true):
            return .missingContact
        case (true, false):
            return .missingPassengers
        case (true, true):
            return .ok
        }
    }
    

    enum PassengerKind {
        case adult, child, infant
    }

    func kind(for slot: PassengerSlot) -> PassengerKind {
        switch slot {
        case .adult:  return .adult
        case .child:  return .child
        case .infant: return .infant
        }
    }

     func dobRange(for slot: PassengerSlot) -> (min: Date, max: Date)? {
        
        guard let departureDate else {
            return nil
        }

        let departBase = normalizedDate(departureDate)

        switch kind(for: slot) {

        // =====================================================
        // ADULT
        //
        // DOB <= departure - 12y
        // =====================================================
        case .adult:

            let maxDOB = addingYears(-12, to: departBase)

            let minDOB = addingYears(-120, to: departBase)

            return (minDOB, maxDOB)

        // =====================================================
        // CHILD
        //
        // ONEWAY:
        // (departure - 12y) < DOB <= (departure - 2y)
        //
        // ROUNDTRIP:
        // (return - 12y) < DOB <= (departure - 2y)
        // =====================================================
        case .child:

            let lowerBase: Date

            if isRoundTripBooking,
               let returnDate {

                lowerBase = addingYears(
                    -12,
                    to: normalizedDate(returnDate)
                )

            } else {

                lowerBase = addingYears(
                    -12,
                    to: departBase
                )
            }

            let minDOB = addingDays(1, to: lowerBase)

            let maxDOB = addingYears(-2, to: departBase)

            return (minDOB, maxDOB)

        // =====================================================
        // INFANT
        //
        // ONEWAY:
        // DOB > departure - 2y
        //
        // ROUNDTRIP:
        // DOB > return - 2y
        // =====================================================
        case .infant:

            let lowerBase: Date

            if isRoundTripBooking,
               let returnDate {

                lowerBase = addingYears(
                    -2,
                    to: normalizedDate(returnDate)
                )

            } else {

                lowerBase = addingYears(
                    -2,
                    to: departBase
                )
            }

            let minDOB = addingDays(1, to: lowerBase)

            let maxDOB = departBase

            return (minDOB, maxDOB)
        }
    }
    
    func expiryRange() -> (min: Date, max: Date)? {

        guard let departureDate else {
            return nil
        }

        let cal = Calendar.current

        let baseDate: Date

        if isRoundTripBooking,
           let returnDate {

            baseDate = normalizedDate(returnDate)

        } else {

            baseDate = normalizedDate(departureDate)
        }

        guard let minExpiry = cal.date(
            byAdding: .month,
            value: 6,
            to: baseDate
        ) else {
            return nil
        }

        let maxExpiry = cal.date(
            byAdding: .year,
            value: 30,
            to: minExpiry
        )!
        
        print("departure =", departureDate)
        print("return =", returnDate)

        print("baseDate =", baseDate)

        print("minExpiry raw =", minExpiry)

        print(
            "minExpiry format =",
            formatDDMMYYYY(minExpiry)
        )

        return (
            normalizedDate(minExpiry),
            normalizedDate(maxExpiry)
        )
    }
    
    
    private func addingYears(
        _ years: Int,
        to date: Date
    ) -> Date {

        let cal = dobCalendar

        let normalized = normalizedDate(date)

        var comp = cal.dateComponents(
            [.year, .month, .day],
            from: normalized
        )

        comp.year! += years

        return cal.date(from: comp)!
    }
    
    
    private func addingDays(
        _ days: Int,
        to date: Date
    ) -> Date {

        let cal = dobCalendar

        let normalized = normalizedDate(date)

        let shifted = cal.date(
            byAdding: .day,
            value: days,
            to: normalized
        )!

        return normalizedDate(shifted)
    }
    
    // MARK: - Booking Summary (lấy giá lần đầu)

    @MainActor
    func fetchBookingSummaryAndApplyPrice() async {
        print("API SUMMARY!!! ")
        guard let bid = bookingId, !bid.isEmpty else {
            toast("Booking is not ready.")
            return
        }

        do {
            let env = try await bookingSummaryUC.execute(bookingId: bid)
            self.lastBookingSummaryEnvelope = env

            if env.success {
                guard let data = env.data else {
                    toast("Summary is missing data.")
                    return
                }

                // 1️⃣ APPLY PRICE (LOGIC CŨ – KHÔNG ĐỤNG)
                if let priceDetail = data.bookingPriceDetail {
                    let priceEnv = PriceDetailsEnvelope(
                        success: true,
                        data: priceDetail,
                        code: env.code,
                        message: env.message,
                        localizedMessage: env.localizedMessage,
                        errors: env.errors,
                        currentTime: env.currentTime,
                        traceId: env.traceId
                    )

                    applyPriceEnvelope(priceEnv)
                    lastPriceEnvelope = priceEnv
                    lastPriceAt       = env.currentTime
                    lastPriceTraceId  = env.traceId
                }

                // 2️⃣ 🔥 SAVE BOOKING SUMMARY DATA (ĐÚNG – KHÔNG BỊA)
                saveBookingSummaryData(data)
                updatePaymentCountdown(from: env) // <-- gọi hàm mới
                
                // --- 🔥 ADD: map confirmedBookingInfo CHỈ CHO PAYMENT CARD
                self.confirmedBookingInfo = ConfirmBookingData.simpleMap(
                    passengers: data.passengers,
                    flightSummary: data.flightSummary,
                    bookingPriceDetail: data.bookingPriceDetail
                )

                // 3️⃣ FINAL UI STATE (LOGIC CŨ)
                self.showBookingFailedPopup = false
                self.lastBusinessError = nil

            } else {
                // ❌ GIỮ NGUYÊN TOÀN BỘ LOGIC ERROR CŨ CỦA MÀY
                handleBookingSummaryBusinessError(env)
            }

        } catch {
            handleBookingSummaryNetworkError(error)
        }
    }
    
    private var dobCalendar: Calendar {

        var cal = Calendar(identifier: .gregorian)

        cal.locale = Locale(identifier: "en_US_POSIX")

        cal.timeZone = TimeZone(secondsFromGMT: 0)!

        return cal
    }
    
    @MainActor
    func updatePaymentCountdown(from summary: BookingSummaryEnvelope) {
        guard let data = summary.data else { return }

        // 1️⃣ Lấy expiresIn từ server
        let expiresInSecs = max(data.expiresInSeconds ?? 0, 0)
        self.passengerPaymentExpiresInSeconds = expiresInSecs

        // 2️⃣ Lấy timestamp server hiện tại hoặc giờ máy fallback
        let nowMs = Int64(Date().timeIntervalSince1970 * 1000)
        let serverNowMs = summary.currentTime ?? nowMs

        // 3️⃣ Tính timestamp tuyệt đối kết thúc
        self.passengerPaymentExpiresAtMs = serverNowMs + Int64(expiresInSecs * 1000)

        // 4️⃣ Tính remaining seconds dựa trên giờ hiện tại
        let remainingSecs = max(Int((self.passengerPaymentExpiresAtMs! - nowMs) / 1000), 0)
        self.passengerPaymentRemainingSeconds = remainingSecs

        // 5️⃣ Tùy chọn: hiển thị minutes:seconds
        let minutes = remainingSecs / 60
        let seconds = remainingSecs % 60
        print("Payment countdown: \(minutes) phút \(seconds) giây")
    }
    
    @MainActor
    private func saveBookingSummaryData(_ data: BookingSummaryData) {
        
        // 1️⃣ SAVE CONTACT
        self.summaryContact = data.contactInfo

        // 2️⃣ SAVE PASSENGERS
        self.summaryPassengers = data.passengers ?? []

        // 3️⃣ SAVE FLIGHT SUMMARY (UI ticket)
        self.flightSummaries = data.flightSummary ?? []
        
        // 🔥 2️⃣ MAP → model (QUAN TRỌNG)
           if let c = data.contactInfo {
               self.model.title = c.title
               self.model.firstName = c.firstName
               self.model.lastName = c.lastName
               self.model.email = c.email
               self.model.phoneNumber = c.phoneNumber
               self.model.phoneCode = c.dialCode ?? "+84"
               self.model.contactCountryCode = c.countryCode
           }
    
        
       
        // 🔥 3️⃣ MAP → passengers
        mapSummaryPassengersToEntries(data.passengers)
        // 🔥 thêm dòng này
        mapSummaryExtras(data)
        // 6️⃣ 🔥 MAP EXTRA → DÙNG CHUNG STATE (QUAN TRỌNG)
        if let price = data.bookingPriceDetail {
            // ✅ COUNT
            self.lastMealSelectedCount     = price.mealQuantity
            self.lastBaggageSelectedCount = price.baggageQuantity
            // ✅ TOTAL
            self.setMealConfirmTotal(
                amount: price.mealTotalAmount,
                code: price.currencyCode
            )
            
            self.setBaggageConfirmTotal(
                amount: price.baggageTotalAmount,
                code: price.currencyCode
            )
        }
        
        // 🔥 4️⃣ MAP ITINERARY IDS (QUAN TRỌNG NHẤT)
        var map: [ItineraryType: String] = [:]

        for item in data.flightSummary ?? [] {
            guard let type = item.itineraryType else { continue }
            map[type] = item.id
        }

        self.itineraryIds = map

        print("🔥 ID MAP:", map)
        

    }
    
    @MainActor
    private func mapSummaryExtras(_ data: BookingSummaryData) {

        selectedMeals.removeAll()
        selectedBaggage.removeAll()
      
        
        let passengers = data.passengers ?? []

        // 1️⃣ map flightId -> TripLeg
        var itineraryIdToLeg: [String: TripLeg] = [:]

        for flight in data.flightSummary ?? [] {
            guard let id = flight.id,
                  let type = flight.itineraryType else { continue }

            let leg: TripLeg = (type == .outbound)
                ? .depart
                : .return

            itineraryIdToLeg[id] = leg
        }

        // 2️⃣ index pax
        var adultIndex = 1
        var childIndex = 1
        var infantIndex = 1

        // 3️⃣ loop passengers
        for p in passengers {

            let paxKey: String

            switch p.type {
            case "ADT":
                paxKey = "adult_\(adultIndex)"
                adultIndex += 1

            case "CHD":
                paxKey = "child_\(childIndex)"
                childIndex += 1

            case "INF":
                paxKey = "infant_\(infantIndex)"
                infantIndex += 1

            default:
                continue
            }

            // 4️⃣ lấy extra map
            guard let extraMap = p.extraServiceMap else { continue }

            // 5️⃣ loop theo từng flight
            // 5️⃣ loop theo từng flight
            for (flightId, services) in extraMap {

                guard let leg = itineraryIdToLeg[flightId] else { continue }

                for svc in services {

                    let key = "\(leg == .depart ? "depart" : "return")|\(paxKey)"

                    switch svc.serviceType {

                    case "Meal":
                        // dùng serviceCode hoặc serviceName tùy BE map
                        selectedMeals[key] = svc.serviceCode

                    case "Baggage":
                        selectedBaggage[key] = svc.serviceCode

                    default:
                        continue
                    }
                }
            }
        }

        print("✅ RESTORED MEALS:", selectedMeals)
        print("✅ RESTORED BAGGAGE:", selectedBaggage)
    }
    
    
    @MainActor
    func mapSummaryPassengersToEntries(_ passengers: [BookingSummaryData.Passenger]?) {

        guard let passengers else {
            self.passengers = [:]
            return
        }

        var newEntries: [PassengerSlot: PassengerEntry] = [:]

        let adults = passengers.filter { $0.type == "ADT" }
        let children = passengers.filter { $0.type == "CHD" }
        let infants = passengers.filter { $0.type == "INF" }

        // ✅ ADULT
        for (index, p) in adults.enumerated() {
            let slot: PassengerSlot = .adult(index + 1)

            let entry = makeEntry(p, slot: slot)
            newEntries[slot] = entry
        }

        // ✅ CHILD
        for (index, p) in children.enumerated() {
            let slot: PassengerSlot = .child(index + 1)

            let entry = makeEntry(p, slot: slot)
            newEntries[slot] = entry
        }

        // ✅ INFANT
        for (index, p) in infants.enumerated() {
            let slot: PassengerSlot = .infant(index + 1)

            let entry = makeEntry(p, slot: slot)
            newEntries[slot] = entry
        }

        self.passengers = newEntries

        print("✅ FINAL passengers:", newEntries.keys)
        print("✅ SÔ LƯƠNG  passengers 2:",   self.passengers.count)
        print("✅ isRoundTrip",  isRoundTrip)
    
    }
    
    func makeEntry(_ p: BookingSummaryData.Passenger, slot: PassengerSlot) -> PassengerEntry {
        PassengerEntry(
            slot: slot,
            slotKey: slotKey(from: slot),
            title: p.title,
            firstName: p.firstName,
            lastName: p.lastName,
            dob: formatDate(p.dateOfBirth),
            nationality: p.countryCode,
            nationalityCode: p.countryCode,
            idOrPassport: p.idCardPassportNo ?? "",
            passportNumber: p.passportNo ?? "",
            countryOfIssue: p.passportIssueCountryCode ?? "",
            countryOfIssueCode: p.passportIssueCountryCode,
            expiryDate: formatDate(p.passportExpiryDate ?? ""),
            passportIssueCountryCode: p.passportIssueCountryCode
        )
    }
    
    
    private func normalizedDate(_ date: Date) -> Date {

        // Extract bằng LOCAL calendar
        let localCal = Calendar.current

        let comps = localCal.dateComponents(
            [.year, .month, .day],
            from: date
        )

        // Rebuild bằng UTC calendar
        var utcCal = Calendar(identifier: .gregorian)

        utcCal.timeZone = TimeZone(secondsFromGMT: 0)!

        return utcCal.date(from: comps)!
    }
    

    func slotKey(from slot: PassengerSlot) -> String {
        switch slot {
        case .adult(let i): return "adult_\(i)"
        case .child(let i): return "child_\(i)"
        case .infant(let i): return "infant_\(i)"
        }
    }

    func formatDate(_ apiDate: String) -> String {
        // "2026-04-01" -> "01/04/2026"
        let parts = apiDate.split(separator: "-")
        guard parts.count == 3 else { return apiDate }
        return "\(parts[2])/\(parts[1])/\(parts[0])"
    }
    
    
    // MARK: - Map SelectedTickets
       @MainActor
     func mapSelectedTickets(from bookingData: ConfirmBookingData) {
           // Lấy tất cả SelectedCard từ mapper
           let allCards = ConfirmBookingMapper.mapSelectedCards(from: bookingData)

           self.selectedCards = allCards

           // Gán depart / return dựa theo leg
           self.selectedDepartTicket = allCards.first(where: { $0.leg == .depart })?.card
           self.selectedReturnTicket = allCards.first(where: { $0.leg == .return_ })?.card
        
       }
    

    @MainActor
    private func handleBookingSummaryBusinessError(_ env: BookingSummaryEnvelope) {
        let dto = CommonAPIErrorDTO(
            code: env.code,
            message: env.message,
            localizedMessage: env.localizedMessage,
            success: env.success,
            traceId: env.traceId,
            currentTime: env.currentTime,
            errors: env.errors?.map {
                .init(
                    code: $0.code,
                    message: $0.message,
                    localizedMessage: $0.localizedMessage
                )
            }
        )

        handleCommonAPIError(dto)

        let code    = dto.resolvedCode()
        let message = dto.resolvedMessage
        let (t, s)  = mapBanner(for: code)

        self.failedBannerTitle = t
        self.failedBannerSubtitle = s

        // ✅ FIX ĐÚNG TYPE
        self.lastBusinessError = dto.errors?.first.map {
            CommonAPIErrorDetails(
                code: $0.code ?? code,
                message: $0.message ?? message,
                localizedMessage: $0.localizedMessage ?? message,
                field: nil
            )
        }

        self.showBookingFailedPopup = true
        toast(message)
    }


    @MainActor
    private func handleBookingSummaryNetworkError(_ error: Error) {
        var dto: CommonAPIErrorDTO?

        if case let APIError.api(apiDTO) = error {
            dto = apiDTO
            handleCommonAPIError(apiDTO)
        } else if let apiDTO = error as? CommonAPIErrorDTO {
            dto = apiDTO
            handleCommonAPIError(apiDTO)
        }

        let code = dto?.resolvedCode() ?? "UNKNOWN"
        let msg  = dto?.resolvedMessage ?? error.localizedDescription

        let (t, s) = mapBanner(for: code)
        self.failedBannerTitle = t
        self.failedBannerSubtitle = s
        self.showBookingFailedPopup = true
        self.lastBusinessError = dto?.errors?.first.map {
            CommonAPIErrorDetails(
                code: $0.code ?? code,
                message: $0.message ?? msg,
                localizedMessage: $0.localizedMessage ?? msg,
                field: nil
            )
        }


        toast("Booking summary failed: \(msg)")
    }
    
    
    @MainActor
    func hydrateSelectedTicketsForResume() {

        guard !flightSummaries.isEmpty else {
            print("❌ No flightSummaries")
            return
        }

        let totalPrice = lastPriceEnvelope?.data?.totalAmount ?? 0

        let result = ResumePaymentTicketMapper.mapTickets(
            summaries: flightSummaries,
            totalPrice: totalPrice
        )

        self.selectedDepartTicket = result.depart
        self.selectedReturnTicket = result.return

        print("✅ Resume tickets hydrated",
              result.depart != nil,
              result.return != nil)
    }

    
    private func validatePhoneNumber(_ raw: String) -> String? {
        let trimmedValue = raw.trimmingCharacters(in: .whitespacesAndNewlines)

        // 1) Chưa nhập
        if trimmedValue.isEmpty {
            return "Phone number is required"
        }

        // 2) Lấy đúng số ra (bỏ space, dấu - , (), …)
        let digits = trimmedValue.filter { $0.isNumber }

        if digits.isEmpty {
            return "Phone number is invalid"
        }

        // 3) < 7 digits
        if digits.count < 7 {
            return "Phone number must be at least 7 digits"
        }

        // 4) > 12 digits
        if digits.count > 12 {
            return "Phone number must be no more than 12 digits."
        }

        // 5) Hợp lệ
        return nil
    }

    private func validateName(_ raw: String, field: String) -> String? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)

        // Required
        if trimmed.isEmpty {
            return "\(field) is required"
        }

        // ✅ MIN length
        if trimmed.count < 2 {
            return "\(field) must be at least 2 characters."
        }

        // ✅ MAX length
        if trimmed.count > 50 {
            return "\(field) must be at most 50 characters."
        }
        

        // ❌ Không số, không ký tự đặc biệt
        let disallowed = CharacterSet.decimalDigits
            .union(.punctuationCharacters)
            .union(.symbols)

        if trimmed.unicodeScalars.contains(where: { disallowed.contains($0) }) {
            return "\(field) cannot contain numbers or special characters."
        }

        // ❌ Không cho dấu tiếng Việt
        let vietnameseDiacritics = CharacterSet(
            charactersIn:
            "àáảãạâầấẩẫậăằắẳẵặèéẻẽẹêềếểễệìíỉĩị" +
            "òóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵđ" +
            "ÀÁẢÃẠÂẦẤẨẪẬĂẰẮẲẴẶÈÉẺẼẸÊỀẾỂỄỆÌÍỈĨỊ" +
            "ÒÓỎÕỌÔỒỐỔỖỘƠỜỚỞỠỢÙÚỦŨỤƯỪỨỬỮỰỲÝỶỸỴĐ"
        )

        if trimmed.unicodeScalars.contains(where: { vietnameseDiacritics.contains($0) }) {
            return "\(field) cannot contain accented characters."
        }

        return nil
    }
    

    private func validateFirstName(_ raw: String, field: String) -> String? {
        
        // Trim khoảng trắng đầu/cuối
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)

        // ❌ Required
        if trimmed.isEmpty {
            return "\(field) is required"
        }

        // ✅ Min length
//        if trimmed.count < 2 {
//            return "\(field) must be at least 2 characters."
//        }

        // ✅ Max length
        if trimmed.count > 50 {
            return "\(field) must be at most 50 characters."
        }

        // ❌ Không cho số / ký tự đặc biệt
        let disallowed = CharacterSet.decimalDigits
            .union(.punctuationCharacters)
            .union(.symbols)

        if trimmed.unicodeScalars.contains(where: { disallowed.contains($0) }) {
            return "\(field) cannot contain numbers or special characters."
        }

        // ❌ Không cho dấu tiếng Việt
        let vietnameseDiacritics = CharacterSet(
            charactersIn:
            "àáảãạâầấẩẫậăằắẳẵặ" +
            "èéẻẽẹêềếểễệ" +
            "ìíỉĩị" +
            "òóỏõọôồốổỗộơờớởỡợ" +
            "ùúủũụưừứửữự" +
            "ỳýỷỹỵđ" +
            "ÀÁẢÃẠÂẦẤẨẪẬĂẰẮẲẴẶ" +
            "ÈÉẺẼẸÊỀẾỂỄỆ" +
            "ÌÍỈĨỊ" +
            "ÒÓỎÕỌÔỒỐỔỖỘƠỜỚỞỠỢ" +
            "ÙÚỦŨỤƯỪỨỬỮỰ" +
            "ỲÝỶỸỴĐ"
        )

        if trimmed.unicodeScalars.contains(where: { vietnameseDiacritics.contains($0) }) {
            return "\(field) cannot contain accented characters."
        }

        return nil
    }

    
    private func validateIdOrPassportDigitsOnly(_ raw: String) -> String? {
        let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)

        if value.isEmpty {
          //  return "Passport number is required"
            return nil
        }

        if value.count > 50 {
            return "Passport number must not exceed 50 characters."
        }

        // CHỈ cho chữ + số (A–Z, a–z, 0–9), không ký tự đặc biệt
        let allowed = CharacterSet.alphanumerics
        if value.unicodeScalars.contains(where: { !allowed.contains($0) }) {
            return "Passport number can only contain letters and digits."
        }

        return nil
    }


    private func validatePassportNumber(_ raw: String) -> String? {
        let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)

        if value.isEmpty {
            return "Passport number is required"
        }

        if value.count > 16 {
            return "Passport number must not exceed 16 characters."
        }

        // CHỈ cho chữ + số (A–Z, a–z, 0–9), không ký tự đặc biệt
        let allowed = CharacterSet.alphanumerics
        if value.unicodeScalars.contains(where: { !allowed.contains($0) }) {
            return "Passport number can only contain letters and digits."
        }

        return nil
    }
    

    @MainActor
    func resetForNewTrip() {
        // Booking core
        hasInitialBooking = false
        bookingId = nil
        bookingState = .idle
        submitPassengersState = .idle
        itineraryIds = [:]

        // Passengers
        passengers = [:]
        editingSlot = nil
        slotUsingContactForPassenger = nil
        prefillPassengerFormFromContact = false

        // Extras
        selectedMeals = [:]
        selectedBaggage = [:]
        lastBaggageConfirm = nil
        lastMealConfirm = nil
        lastBaggageSelectedCount = 0
        lastMealSelectedCount = 0
        includedBaggageByLeg = [:]
       // extraServices = []
      //  extraServicesByLeg.removeAll()
        selectedMeals.removeAll()
        selectedBaggage.removeAll()
        departHasMeal = false
        returnHasMeal = false
        departHasBaggage = false
        returnHasBaggage = false
        
      //  extraServicesByLeg = [:]

        baggageServicesByLeg.removeAll()   // ✅
        mealServicesByLeg.removeAll()      // ✅
        extraServiceState = .idle
        extraStatus = [:]
        hasExtraByType = [:]

        // Revalidate
        revalidatePassportMandatory = false
        revalidateExtraServices = []
        revalidateExpiredAt = nil
        revalidateValid = true

        // Price
        lastPriceEnvelope = nil
        priceLines = []
        priceBaggageQuantity = 0
        priceMealQuantity = 0
        priceOriginalAmount = 0
        priceTotalAmount = 0
        priceServiceFee = 0
        priceBaggageTotalAmount = 0
        priceMealTotalAmount = 0
        priceCurrency = "USD"
        lastPriceTraceId = nil
        lastPriceAt = nil
        lastBookingSummaryEnvelope = nil

        // Payment
        paymentCheckoutState = .idle
        lastPaymentEnvelope = nil
        lastPaymentId = nil
        lastPaymentApprovalURL = nil
        lastPaymentExpiredAt = nil
        paymentExpiresInSeconds = nil
        paymentRemainingSeconds = 0
        showPayPalSheet = false
      //  showPaymentWebView = false
       // paymentURL = nil
        showPaymentFailedPopup = false
        paymentFailedErrors = []
        paymentFailedBannerTitle = nil
        paymentFailedBannerSubtitle = nil
        isCheckingPaymentStatus = false
        paymentStatusMessage = ""

        // Confirm booking + fee changed
        confirmBookingState = .idle
        confirmedBookingInfo = nil
        lastCheckFeeResponse = nil
        feeChanged = false
        feeChangedOldAmount = 0
        feeChangedNewAmount = 0
        feeChangedCurrency = "USD"
        feeChangedDiff = 0
        showPriceUpdatedSheet = false
        lastFareChangeContext = nil
        priceUpdatedPreviousText = ""
        priceUpdatedNewText = ""
        priceUpdatedDiffText = ""

        // Error banners
        lastBusinessError = nil
        bookingFailedErrors = []
        failedBannerTitle = nil
        failedBannerSubtitle = nil
        showBookingFailedPopup = false

        // Departure date
        departureDate = nil
        returnDate = nil

        // 🔥 CONTACT FORM
        resetContactInfo()            // clear title, firstName, lastName, email, phone, area code...
        isContactSaved = false
        model.useForPassenger = false

        // 🔥 PASSENGER FORM (clear dob, nationality, passport fields + ISO code)
        resetPassengerFields()
        requiredFields = []

        // 🔥 COUNTRY SEARCH CACHE (nationality / country of issue / area code API)
        countrySearchDebounceTask?.cancel()
        countryInflightTask?.cancel()
        countryResults = []
        areaCodesFromAPI = []
        selectedAreaCode = nil
        nationalityCodeSelected = nil
        issueCountryCodeSelected = nil

        // 🔥 API passenger cache
        lastPassengerInfoResponse = nil
        savedContactFromAPI = nil
        savedPassengersFromAPI = []
        
        // Passenger payment countdown
        passengerPaymentExpiresInSeconds = 0
        passengerPaymentRemainingSeconds = 0
        passengerPaymentExpiresAtMs = nil
        
      
        
    }
    
    /// Dùng cho countdown để khi app resume thì nó nhảy đúng.
    func refreshPassengerPaymentRemainingUsingServerExpiry(now: Date = Date()) {
        guard let expiresMs = passengerPaymentExpiresAtMs else {
            passengerPaymentRemainingSeconds = 0
            return
        }

        let nowMs = Int64(now.timeIntervalSince1970 * 1000)
        let diffMs = expiresMs - nowMs

        if diffMs <= 0 {
            passengerPaymentRemainingSeconds = 0
        } else {
            passengerPaymentRemainingSeconds = Int(diffMs / 1000)
        }
    }
    
}

extension PassengerInfoViewModel {

    /// Có passenger nhưng còn người chưa nhập đủ
    var hasIncompletePassengers: Bool {
        guard !passengers.isEmpty else { return false }
        return passengers.values.contains { !$0.isComplete }
    }

    /// Có passenger và tất cả đều đầy đủ
    var hasAllPassengersComplete: Bool {
        guard !passengers.isEmpty else { return false }
        return passengers.values.allSatisfy { $0.isComplete }
    }
    
    
}


