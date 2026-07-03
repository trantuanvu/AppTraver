//
//  PaymentStatusUseCase.swift
//  Eluxia
//
//  Created by admin on 12/11/25.
//

//import Foundation
//// PaymentStatusUseCase.swift
//import Foundation
//
// struct PaymentStatusUseCase {
//    private let repo: PaymentStatusRepository
//
//    public init(repo: PaymentStatusRepository = PaymentStatusRepositoryImpl()) {
//        self.repo = repo
//    }
//
//    // This method fetches the payment status from the repository.
//    public func execute(paymentId: String) async throws -> PaymentStatusResponse {
//        return try await repo.fetchPaymentStatus(paymentId: paymentId)
//    }
//}



// PaymentStatusUseCase.swift
import Foundation

struct PaymentStatusUseCase {
    private let repo: PaymentStatusRepository

    public init(repo: PaymentStatusRepository = PaymentStatusRepositoryImpl()) {
        self.repo = repo
    }

    // Fetch payment status and return a message based on the status
    public func execute(paymentId: String) async throws -> String {
        // Gọi API để lấy trạng thái thanh toán
        let response = try await repo.fetchPaymentStatus(paymentId: paymentId)
        
        // Dựa vào trạng thái trả về, xử lý và trả về thông báo phù hợp
        switch response.data {
        case "PROCESSING":
           // return "Payment is processing. Please wait."
            return "PROCESSING"
        case "FAILED":
           
            return "FAILED"
        case "PAID":
           // return "Payment was successful. Thank you for your purchase!"
            return "PAID"
        case "UNPAID":
           // return "Payment has not started yet. Please initiate payment."
            return "UNPAID"
        default:
            return "Unknown payment status."
        }
    }
}
