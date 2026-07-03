//
//  DayCell.swift
//  Eluxia
//
//  Created by admin on 6/9/25.
//

import SwiftUI

struct DayCell: View {
    var date: Date
    var departDate: Date
    var arriveDate: Date?
    var selectedTab: DatePickerBottomSheetView.Tab
    var showTwoSegments: Bool
    
    private let calendar = Calendar.current
    
    var body: some View {
        let isDepart = calendar.isDate(date, inSameDayAs: departDate)
        let isArrive = arriveDate != nil && calendar.isDate(date, inSameDayAs: arriveDate!)
        let isInRange = arriveDate != nil && date > departDate && date < arriveDate!
        
        Text("\(calendar.component(.day, from: date))")
            .frame(width: 36, height: 36)
            .background(
                isDepart ? Color(hex: "#345091") :
                isArrive ? Color(hex: "#FF98B2") :
                isInRange ? Color(hex: "#E5E7EB") : Color.clear
            )
            .foregroundColor(isDepart || isArrive ? .white : Color(hex: "#0F1330"))
            .clipShape(Circle())
    }
}
