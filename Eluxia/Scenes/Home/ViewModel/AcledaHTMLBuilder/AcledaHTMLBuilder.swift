


import Foundation

enum AcledaHTMLBuilder {

    static func build(data: PaymentCheckoutData,bookingId: String) -> String {

        let actionUrl = data.actionUrl ?? ""

        let merchantId = data.merchantId ?? ""
        let sessionId = data.sessionId ?? ""
        let tokenId = data.tokenId ?? ""

        let description = data.description ?? ""
        let expiryTime = data.expiryTime ?? 5
        let amount = data.amount ?? "0"
        let quantity = data.quantity ?? 1
        let item = data.item ?? ""

        let invoiceId = data.invoiceId ?? ""
        let transactionId = data.transactionId ?? ""
        let paymentId = data.paymentId ?? ""

        print("============== ACLEDA FORM ==============")
        print("ACTION =", actionUrl)
        print("merchantId =", merchantId)
        print("sessionId =", sessionId)
        print("tokenId =", tokenId)
        print("invoiceId =", invoiceId)
        print("transactionId =", transactionId)
        print("amount =", amount)
        print("paymentId =", paymentId)
        print("bookingId =", bookingId)
        print("=========================================")

        return """
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="utf-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">

            <script>
                function disableBack() {
                    window.history.forward();
                }

                window.onload = function() {
                    disableBack();
                    document.getElementById("_TestForm").submit();
                };

                window.onpageshow = function(evt) {
                    if (evt.persisted) {
                        disableBack();
                    }
                };
            </script>

        </head>

        <body>

        <form id="_TestForm"
              name="_TestForm"
              action="\(actionUrl)"
              method="post">

            <input type="hidden" id="merchantID" name="merchantID" value="\(merchantId)">
            <input type="hidden" id="sessionid" name="sessionid" value="\(sessionId)">
            <input type="hidden" id="paymenttokenid" name="paymenttokenid" value="\(tokenId)">
            <input type="hidden" id="description" name="description" value="\(description)">
            <input type="hidden" id="expirytime" name="expirytime" value="\(expiryTime)">
            <input type="hidden" id="amount" name="amount" value="\(amount)">
            <input type="hidden" id="quantity" name="quantity" value="\(quantity)">
            <input type="hidden" id="item" name="item" value="\(item)">
            <input type="hidden" id="invoiceid" name="invoiceid" value="\(invoiceId)">
            <input type="hidden" id="currencytype" name="currencytype" value="USD">
            <input type="hidden" id="transactionID" name="transactionID" value="\(transactionId)">

           
        <input type="hidden"
               id="successUrlToReturn"
               name="successUrlToReturn"
               value="https://stg.eluxia.org/en/payment/\(paymentId)/callback?status=success&orderKey=\(bookingId)">

        <input type="hidden"
               id="errorUrl"
               name="errorUrl"
               value="https://stg.eluxia.org/en/payment/\(paymentId)/callback?status=cancel&orderKey=\(bookingId)"> 
        

            <input type="submit"
                   id="submitBtn"
                   value="Submit"
                   style="display:none">

        </form>

        </body>
        </html>
        """
    }
}
