////
////  CancelBookingViewModel.swift
////  Eluxia
////
////  Created by admin on 3/12/25.
////
//
//
////  CancelBookingViewModel.swift
////  Eluxia

import Foundation

enum CancelPreSubmitResult {
    case ok
    case missingPassengers
    case missingReason
}

@MainActor
final class CancelBookingViewModel: ObservableObject {

    // header info (bookingId, bookingCode)
    @Published private(set) var header: CancelBookingScreenModel?
    // list flight cho UI (bind để toggle checkbox)
    @Published var flights: [CancelBookingFlightItem] = []

    @Published private(set) var isLoading: Bool = false
    @Published private(set) var isSubmitting: Bool = false
    @Published private(set) var errorMessage: String?

    // Reason
    let reasonOptions: [CancelReason] = CancelReason.allCases
    @Published var selectedReason: CancelReason? = nil
    @Published var customReason: String = ""
    @Published var showReasonError: Bool = false

    // Service fee demo (có thể sửa khi BE trả)
    var serviceFee: Double = -10.0
    // FIX: helper cho View biết có fee hay không
    var hasCancellationFee: Bool {
        totalCancellationFee > 0
    }

    private let useCase: CancelMyBookingUseCaseType
    private let currencyCode: String

    init(
        useCase: CancelMyBookingUseCaseType = CancelMyBookingUseCase(),
        currencyCode: String = "USD"
    ) {
        self.useCase = useCase
        self.currencyCode = currencyCode
    }

    // MARK: - Call API (Get cancel info)

    func loadCancelData(bookingId: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await useCase.execute(bookingId: bookingId)

            guard response.success, let data = response.data else {
                errorMessage = "Unable to load cancellation info."
                isLoading = false
                return
            }

            let ui = CancelBookingUIMapper.map(data, currencyCode: currencyCode)
            self.header = ui
            self.flights = ui.flights

        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    // MARK: - Toggle flight / passenger

    func toggleFlight(_ flightId: String, isOn: Bool) {
        guard let idx = flights.firstIndex(where: { $0.id == flightId }) else { return }
        guard flights[idx].cancelAllowed else { return }

        flights[idx].isSelected = isOn
        flights[idx].passengers = flights[idx].passengers.map { p in
            var copy = p
            copy.isSelected = isOn && p.cancelAllowed
            return copy
        }
    }

    func togglePassenger(flightId: String, passengerId: String, isOn: Bool) {
        guard let fIndex = flights.firstIndex(where: { $0.id == flightId }) else { return }
        guard let pIndex = flights[fIndex].passengers.firstIndex(where: { $0.id == passengerId }) else { return }
        guard flights[fIndex].passengers[pIndex].cancelAllowed else { return }

        flights[fIndex].passengers[pIndex].isSelected = isOn

        // nếu còn ít nhất 1 passenger chọn -> flight selected
        let anySelected = flights[fIndex].passengers.contains { $0.isSelected }
        flights[fIndex].isSelected = anySelected
    }

    // MARK: - Summary

    var selectedPassengers: [CancelBookingPassengerItem] {
        flights.flatMap { $0.passengers.filter { $0.isSelected } }
    }

    var selectedFlightsCount: Int {
        flights.filter { $0.passengers.contains { $0.isSelected } }.count
    }

    var totalCancellationFee: Double {
        selectedPassengers.reduce(0) { $0 + $1.cancelFee }
    }

    var totalRefundAmount: Double {
        selectedPassengers.reduce(0) { $0 + $1.estimateRefund }
    }

    // nếu cần show fee per flight
    func totalCancellationFeeForFlight(_ flight: CancelBookingFlightItem) -> String {
        let sum = flight.passengers
            .filter { $0.isSelected }
            .reduce(0) { $0 + $1.cancelFee }

        // ❌ KHÔNG đảo dấu ở đây – hiển thị $35.00, $10.00 như design
        return PriceUtils.formatPrice(currencyCode: currencyCode, amount: sum)
    }

//    var totalCancellationFeeText: String {
//        PriceUtils.formatPrice(currencyCode: currencyCode, amount: -abs(totalCancellationFee))
//    }
    
    // ✅ FIX: format lại cho đẹp
    var totalCancellationFeeText: String {
        let fee = totalCancellationFee

        // nếu = 0 → chỉ show dấu "-"
        guard fee > 0 else {
            return "-"   // ✅ hiển thị "-" màu đen
        }

        // format số dương rồi thêm dấu trừ phía trước: -$16.90
        let formatted = PriceUtils.formatPrice(currencyCode: currencyCode,
                                               amount: fee)   // luôn truyền dương
        return "-" + formatted                                // ✅ "-$16.90"
    }


    var serviceFeeText: String {
        PriceUtils.formatPrice(currencyCode: currencyCode, amount: -abs(serviceFee))
    }

    var estimatedRefundText: String {
        PriceUtils.formatPrice(currencyCode: currencyCode, amount: totalRefundAmount)
    }

    // MARK: - Reason validate

    var isReasonValid: Bool {
        guard let reason = selectedReason else { return false }
        if reason == .other {
            return !customReason.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        return true
    }

    var canSubmit: Bool {
        !selectedPassengers.isEmpty && isReasonValid && !isSubmitting
    }

    
    func submitCancellation() async -> Bool {
        print(">>> submitCancellation tapped")
        // 1. Validate selection & reason
        guard !selectedPassengers.isEmpty else { return false }

        guard isReasonValid else {
            showReasonError = true
            return false
        }

        guard let header = header else { return false }

        isSubmitting = true
        showReasonError = false
        errorMessage = nil

        // 2. Build body
        let itineraries = submitItinerariesPayload

        let requestBody = CancelMyBookingSubmitRequestDTO(
            bookingId: header.bookingId,   // "019ae75c-d7f3-712d-b0c4-b99450c3415f"
            itineraries: itineraries,      // list { id: itineraryId, passengerIds: [...] }
            reason: reasonText             // text user chọn/nhập
        )

        // 3. Call API
        do {
            let response = try await useCase.submitCancellation(requestBody)
            isSubmitting = false
            if response.success, response.data == true {
                          return true
                      } else {
                          errorMessage = "Unable to submit cancellation request."
                          return false
                      }
                  } catch {
                      isSubmitting = false
                      errorMessage = error.localizedDescription
                      return false
                  }
    }

    
    
    // MARK: - Toggle all passengers in a flight

    func toggleAllPassengers(flightId: String, isOn: Bool) {
        guard let index = flights.firstIndex(where: { $0.id == flightId }) else { return }
        guard flights[index].cancelAllowed else { return }

        // set tất cả passenger trong flight đó
        flights[index].passengers = flights[index].passengers.map { p in
            var copy = p
            if p.cancelAllowed {
                copy.isSelected = isOn
            }
            return copy
        }

        // nếu isOn = true => flight được chọn
        // nếu isOn = false => flight unselect
        flights[index].isSelected = isOn
    }
    
    private var reasonText: String {
          guard let reason = selectedReason else { return "" }
          if reason == .other {
              return customReason.trimmingCharacters(in: .whitespacesAndNewlines)
          }
          return reason.title   // hoặc reason.rawValue tuỳ bạn
      }
    
    
    // build payload itineraries: group passengerIds theo flight
      private var submitItinerariesPayload: [CancelMyBookingSubmitItineraryDTO] {
          flights.compactMap { flight in
              let passengerIds = flight.passengers
                  .filter { $0.isSelected }
                  .map { $0.id }

              guard !passengerIds.isEmpty else { return nil }

              return CancelMyBookingSubmitItineraryDTO(
                  id: flight.id,
                  passengerIds: passengerIds
              )
          }
      }
    


}




extension CancelBookingViewModel {

    func validateBeforeSubmit() -> CancelPreSubmitResult {
        if selectedPassengers.isEmpty {
            return .missingPassengers
        }
        if !isReasonValid {
            return .missingReason
        }
        return .ok
    }
}


