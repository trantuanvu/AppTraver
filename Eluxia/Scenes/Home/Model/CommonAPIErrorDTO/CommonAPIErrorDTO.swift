
//
//// MARK: - Error riêng cho UpPrice (ví dụ tăng giá)
struct UpPriceAPIError: LocalizedError {
    let code: String
    let message: String
    let localizedMessage: String

    var errorDescription: String? {
        return localizedMessage.isEmpty ? message : localizedMessage
    }
}



import Foundation

struct CommonAPIErrorDTO: Decodable, LocalizedError {

    let code: String?
    let message: String?
    let localizedMessage: String?
    let success: Bool?
    let traceId: String?
    let currentTime: Int64?
    let errors: [ErrorItem]?

    struct ErrorItem: Decodable {
        let code: String?
        let message: String?
        let localizedMessage: String?
    }

    func resolvedCode() -> String {
        // ưu tiên errors[].code
        if let first = errors?.first,
           let c = first.code, !c.isEmpty {
            return c
        }
        // fallback top-level code
        if let c = code, !c.isEmpty {
            return c
        }
        return "UNKNOWN"
    }

    var resolvedMessage: String {
        if let first = errors?.first {
            return first.localizedMessage?.nonEmpty
                ?? first.message?.nonEmpty
                ?? localizedMessage?.nonEmpty
                ?? message?.nonEmpty
                ?? "Unknown error"
        }
        return localizedMessage?.nonEmpty
            ?? message?.nonEmpty
            ?? "Unknown error"
    }

    var errorDescription: String? { resolvedMessage }
}

fileprivate extension String {
    var nonEmpty: String? { isEmpty ? nil : self }
}
