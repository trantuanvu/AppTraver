//
//  AcledaPaymentForm.swift
//  KFly
//
//  Created by admin on 5/6/26.
//

import Foundation

struct AcledaPaymentForm {

    let actionUrl: String
    let merchantId: String
    let sessionId: String
    let tokenId: String

    let description: String
    let expiryTime: Int

    let amount: String
    let quantity: Int

    let item: String

    let invoiceId: String
    let transactionId: String
}

