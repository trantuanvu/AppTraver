

// MARK: - NEW

enum PaymentGateway: String {
    case paypal = "Paypal"
    case stripe = "Stripe"
    case payWay = "PayWay"
    case acleda = "AcledaMPGS"
    case acledaDeeplink = "AcledaQR"
   
}

import Foundation

public struct PaymentCheckoutEnvelope: Codable, Equatable {
    public let code: String?
    public let message: String?
    public let localizedMessage: String?
    public let success: Bool
    public let data: PaymentCheckoutData?
    public let errors: [PaymentAPIErrorDetails]?
    public let currentTime: Int64?
    public let traceId: String?
}


public struct PaymentCheckoutData: Codable, Equatable {

    public let paymentId: String?
    public let gateway: String?

    public let expiredAt: String?
    public let expiresInSeconds: Int?

    public let actionUrl: String?

    public let merchantId: String?
    public let invoiceId: String?
    public let transactionId: String?

    public let purchaseDate: String?

    public let expiryTime: Int?

    public let amount: String?
    public let item: String?
    public let quantity: Int?

    public let description: String?

    public let sessionId: String?
    public let tokenId: String?
    public let deeplinkUrl: String?
    
    public let successUrl: String?
    public let errorUrl: String?

    // optional để tránh crash
    public let approvalUrl: String?
    public let checkoutUrl: String?
    public let clientSecret: String?
}



public struct PaymentAPIErrorDetails: Codable, Equatable {
    public let code: String
    public let message: String?
    public let localizedMessage: String?
    public let field: String?

    public init(
        code: String,
        message: String?,
        localizedMessage: String?,
        field: String? = nil
    ) {
        self.code = code
        self.message = message
        self.localizedMessage = localizedMessage
        self.field = field
    }
}

// MARK: - NEW

extension PaymentCheckoutData {

    var paymentGateway: PaymentGateway? {
        guard let gateway else { return nil }
        return PaymentGateway(rawValue: gateway)
    }
}

