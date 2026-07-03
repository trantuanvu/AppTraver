

import Foundation

public struct CheckFeeChangedResponse: Decodable {
    public let success: Bool
    public let code: String?
    public let message: String?
    public let localizedMessage: String?
    public let errors: [CommonAPIErrorDetails]?
    public let data: CheckFeeChangedData?
    public let traceId: String?
    public let currentTime: Int64?
}


public struct CheckFeeChangedData: Decodable {
    public let oldAmount: Double
    public let newAmount: Double
    public let currencyCode: String
    public let changed: Bool
    public let changedAmount: Double
}
