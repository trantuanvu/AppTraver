
import Foundation


struct VerifyOtpUseCase {

    private let repository: AuthRepository

    init(repository: AuthRepository) {
        self.repository = repository
    }

    func execute(request: VerifyOtpNewRequest) async throws -> VerifyOtpNewResponse {

        let response = try await repository.verifyOtpNew(request: request)

        // 1️⃣ Backend báo lỗi (success = false)
        if response.success == false {
            throw APIError.custom(response.displayMessage)
        }

        // 2️⃣ Thành công nhưng thiếu data
        guard let data = response.data else {
            throw APIError.custom("Invalid server response.")
        }

        // 3️⃣ Business error: OTP không đúng
        if data.isOtpMatching == false {
            throw APIError.custom(response.displayMessage)
        }

        // 4️⃣ OK
        return response
    }
}


