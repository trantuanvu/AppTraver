
import Foundation

import SwiftData

@Model
class ContactInfoModel {
    var title: String
    var firstName: String
    var lastName: String
    var phoneCode: String
    var phoneNumber: String
    var email: String
    var useForPassenger: Bool
    
    // ✅ NEW: alpha-2 country code cho contact (ví dụ "VN", "US", ...)
      var contactCountryCode: String
    var areaCode: String
    var postalCode: String

    init(title: String = "",
         firstName: String = "",
         lastName: String = "",
         phoneCode: String = "+84",
         phoneNumber: String = "",
         email: String = "",
         useForPassenger: Bool = false,
         contactCountryCode: String = "VN" ,  // ✅ default
         areaCode: String = "",          // ✅ NEW
         postalCode: String = ""
    ) {
        self.title = title
        self.firstName = firstName
        self.lastName = lastName
        self.phoneCode = phoneCode
        self.phoneNumber = phoneNumber
        self.email = email
        self.useForPassenger = useForPassenger
        self.contactCountryCode = contactCountryCode
        self.areaCode = areaCode          // ✅
        self.postalCode = postalCode 
        
    }
}

// MARK: - ContactInfoModel + Formatters

enum NameOrder {
    case western   // FirstName LastName  (Mỹ/Âu)
    case eastern   // LastName FirstName  (VN/Á)
}

extension ContactInfoModel {

    
    /// Trả về họ tên đầy đủ, chỉ dùng firstName + lastName
        func fullName(order: NameOrder = .western) -> String {
            let cleanFirst = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
            let cleanLast  = lastName.trimmingCharacters(in: .whitespacesAndNewlines)

            switch order {
            case .eastern:
                return [cleanLast, cleanFirst].filter { !$0.isEmpty }.joined(separator: " ")
            case .western:
                return [cleanFirst, cleanLast].filter { !$0.isEmpty }.joined(separator: " ")
            }
        }

    /// Uppercased theo yêu cầu UI
    /// Uppercased theo yêu cầu UI
       func fullNameUppercased(order: NameOrder = .western) -> String {
           fullName(order: order).uppercased()
       }

    /// Ví dụ: "+84 388777396"
    var phoneDisplay: String {
        let code = phoneCode.trimmingCharacters(in: .whitespaces)
        let num  = phoneNumber.trimmingCharacters(in: .whitespaces)
        if code.isEmpty { return num }
        if num.isEmpty  { return code }
        return "\(code) \(num)"
    }
}
