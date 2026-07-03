//
//  TimelineColumnView.swift
//  Eluxia
//
//  Created by admin on 27/9/25.
//

import SwiftUI

struct TimelineColumnView: View {
    var body: some View {
        VStack(spacing: 0) {
            TimelineDot()
            TimelineLine()
            TimelineDot()
        }
        .frame(width: 24) // 👉 centerColumnWidth của bạn
    }
}
