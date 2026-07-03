




import Foundation

@MainActor
final class YourFlightViewModel: ObservableObject {

    enum State: Equatable {
        case idle
        case loading
        case loaded
        case error(String)
    }

    @Published var state: State = .idle

    // ===== CÁC PROPERTY CŨ THEO FLIGHT ID =====
    @Published var upItemByFlightId:      [String: UpPriceItemDTO]      = [:]
    @Published var ticketByFlightId:      [String: TicketTypeModel]     = [:]
    @Published var totalByFlightId:       [String: Double]              = [:]
    @Published var cardByFlightId:        [String: UpPriceCardModel]    = [:]
    @Published var ticketListByFlightId:  [String: [TicketTypeModel]]   = [:]

    // Danh sách vé full cho UI
    @Published var ticketList: [TicketTypeModel] = []

    // Dữ liệu theo index (giữ để chỗ khác dùng)
    @Published private(set) var items:   [UpPriceItemDTO]      = []
    @Published private(set) var cards:   [UpPriceCardModel]    = []
//    @Published private(set) var tickets: [TicketTypeModel]     = []
    
    @Published var tickets: [TicketTypeModel] = []
    

    // Raw items + vé/card đang chọn
    @Published var upPriceItems:   [UpPriceItemDTO]   = []
    @Published var selectedTicket: TicketTypeModel?   = nil
    @Published var card:           UpPriceCardModel?  = nil
    @Published var selectedCard:   UpPriceCardModel?  = nil

    // Raw error
    @Published var errorCode: String? = nil
    @Published var errorLocalizedMessage: String? = nil
    private var boundKey: String?

    // Banner/popup text
    @Published var failedBannerTitle: String? = nil
    @Published var failedBannerSubtitle: String? = nil
    @Published var upPriceErrors: [CommonAPIErrorDetails] = []

    // index default
    var defaultSelectedIndex: Int? {
        items.firstIndex(where: { $0.selected == true }) ?? (items.isEmpty ? nil : 0)
    }

    private let useCase = FetchUpPriceUseCase()

    // MARK: - Fetch UpPrice
   
    func fetchUpPrice(for flight: FlightItem, itineraryType: ItineraryType) async {
        state = .loading

        // reset error/banners
        errorCode = nil
        errorLocalizedMessage = nil
        failedBannerTitle = nil
        failedBannerSubtitle = nil
        upPriceErrors = []

        do {
            // 🔹 Chỗ dùng itineraryType: truyền vào UseCase
            let items = try await useCase.execute(
                flightId:      flight.flightId,
                searchId:      flight.searchId,
                itineraryType: itineraryType  // ✅ Dùng tham số mới
            )

            let key = flight.flightId   // giữ logic cũ

            // ===== SUCCESS FLOW (GIỮ NGUYÊN) =====
            self.items        = items
            self.upPriceItems = items

            let mappedTickets = UpPriceUIMapper.mapList(items)
            self.ticketList   = mappedTickets
            self.ticketListByFlightId[key] = mappedTickets

            if let selectedItem = items.first(where: { $0.selected == true }) {
                let mappedSelected = UpPriceUIMapper.mapList([selectedItem]).first
                self.selectedTicket = mappedSelected
                self.upItemByFlightId[key] = selectedItem
                if let t = mappedSelected {
                    self.ticketByFlightId[key] = t
                }
            } else {
                self.selectedTicket = mappedTickets.first
                if let first = mappedTickets.first {
                    self.ticketByFlightId[key] = first
                }
            }

            state = .loaded
        }

        // =========================================================
        // 🔧 HANDLE BACKEND CommonAPIErrorDTO
        // =========================================================
        catch let error as APIError {

            switch error {

            case .api(let dto):

                // 🔥 DEBUG – BẮT BUỘC PHẢI THẤY LOG NÀY
                print("📛 RAW ERROR DTO:", dto)
                print("📛 RAW CODE:", dto.code as Any)
                print("📛 RAW ERRORS:", dto.errors as Any)

                let primaryCode = dto.resolvedCode()
                let message     = dto.resolvedMessage

                print("✅ RESOLVED CODE:", primaryCode)
                print("✅ RESOLVED MESSAGE:", message)

                // ===== Bind raw =====
                self.errorCode = primaryCode
                self.errorLocalizedMessage = message

                // ===== Banner (GIỮ LOGIC CŨ) =====
                let (title, subtitle) = mapUpPriceBanner(for: primaryCode)
                self.failedBannerTitle    = title
                self.failedBannerSubtitle = subtitle

                // ===== Popup errors – ƯU TIÊN errors[] =====
                if let errors = dto.errors, !errors.isEmpty {
                    self.upPriceErrors = errors.map {
                        CommonAPIErrorDetails(
                            code: $0.code ?? primaryCode ?? "UNKNOWN",
                            message: $0.message ?? message,
                            localizedMessage: $0.localizedMessage ?? message,
                            field: nil
                        )
                    }
                } else {
                    let detail = CommonAPIErrorDetails(
                        code: primaryCode ?? "UNKNOWN",
                        message: dto.message ?? message,
                        localizedMessage: message,
                        field: nil
                    )
                    self.upPriceErrors = [detail]
                }

                self.state = .error(message)

            case .custom(let message):
                self.state = .error(message)

            default:
                self.state = .error(error.localizedDescription)
            }
        }
        // =========================================================
        // FALLBACK SYSTEM / NETWORK
        // =========================================================
        catch {
            self.errorCode = "UNKNOWN_ERROR"
            self.errorLocalizedMessage = error.localizedDescription

            let (title, subtitle) = mapUpPriceBanner(for: nil)
            self.failedBannerTitle    = title
            self.failedBannerSubtitle = subtitle

            let detail = CommonAPIErrorDetails(
                code: "UNKNOWN_ERROR",
                message: error.localizedDescription,
                localizedMessage: error.localizedDescription,
                field: nil
            )
            self.upPriceErrors = [detail]

            self.state = .error(error.localizedDescription)
        }
    }


    // MARK: - Select ticket

    func selectTicket(_ ticket: TicketTypeModel) {
        self.selectedTicket = ticket
        print("Selected Ticket ID: \(ticket.id ?? "No ID")")
    }

    // MARK: - Banner mapper (ưu tiên code bên ngoài)

    private func mapUpPriceBanner(for rawCode: String?) -> (String, String) {
        let code = rawCode?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased() ?? ""

        switch code {
        // ===== UpPrice / Fare-specific codes (E12…) =====
        case "E1200201":
            return ("Fare not available",
                    "The selected fare is no longer available.\nPlease search again or select another flight.")
        case "E1200100":
            return ("Cannot retrieve fare",
                    "We’re unable to load the price details for this flight.\nPlease try again in a moment.")
        case "SYSTEM_ERROR":
            return ("System error",
                    "Something went wrong while loading your flight price.\nPlease try again later.")

        // ===== Các mã E13… tái sử dụng từ flow booking/revalidate =====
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
            return ("The flight you chose has sold out",
                    "Don't worry! There are still other flights to choose from.")
        case "E1300103":
            return ("Booking Already Ticketed",
                    "Your booking has already been paid and ticketed. Please close this tab and continue on the updated page.")
        case "E1200204":
            return ("Your search has expired",
                    "Your selected fares may no longer be valid due to inactivity. Please refresh to get the latest fares..")

        // ===== Default =====
        default:
            return ("Unidentified error",
                    "We’re sorry, we cannot load the price for this flight right now.\nPlease search again to continue.")
        }
    }
}
