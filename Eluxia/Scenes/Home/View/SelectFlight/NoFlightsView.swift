//
//  NoFlightsView.swift
//  Eluxia
//
//  Created by admin on 6/10/25.
//

//  NoFlightsView.swift
//  Eluxia
//
//  Created by admin on 6/10/25.
//

import SwiftUI

struct NoFlightsView: View {

    // 🔧 ADDED: 2 mode hiển thị
    enum Mode {
        case empty                 // không có kết quả
        case error(message: String?) // lỗi server
        case noFilteredResults        // lọc local không có -> Reset all
    }

    let mode: Mode

    // 🔧 ADDED: 2 action tách bạch
    var onNewSearch: () -> Void
    var onRetry: () -> Void
    var onResetAll: () -> Void         // reset toàn bộ filter

    var body: some View {
        VStack(spacing: 16) {
            Spacer(minLength: 40)

            // 🔧 ADDED: đổi ảnh theo mode
            Image(imageName)
                .resizable()
                .scaledToFit()
                .frame(width: 382, height: 255)

            // 🔧 ADDED: đổi text theo mode (error chỉ 1 Text theo yêu cầu)
            Text(mainText)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color(hex: "#0F1330"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            // 🔧 ADDED: ẩn subText ở error, chỉ hiện ở empty
            if case .empty = mode {
                Text("Try exploring other dates or start a new search for alternative options.")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#0F1330"))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            Button(action: buttonAction) {
                Text(buttonTitle)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 200, height: 50)
                    .background(Color(hex: "#3A6BB2"))
                    .cornerRadius(12)
            }

            Spacer()
        }
    }

    // MARK: - Private helpers

    private var imageName: String {
        switch mode {
        case .empty: return "couldn't_find"
        case .error: return "couldn't_find_2" // 🔧 ADDED: ảnh khác khi lỗi
        case .noFilteredResults: return "couldn't_find"
        }
    }

    private var mainText: String {
        switch mode {
        case .empty:
            return "We couldn't find any flight for this date."
        case .error:
            // 🔧 ADDED: 1 câu duy nhất theo yêu cầu
            return "Something went wrong. Please try again later."
        
        case .noFilteredResults:
           return "No flights match your filters."
            
        }
    }

    private var buttonTitle: String {
        switch mode {
        case .empty: return "Change search"
        case .error: return "Retry"
        case .noFilteredResults: return "Reset all"
        }
    }

    private func buttonAction() {
        switch mode {
        case .empty: onNewSearch()   // mở màn search lại
        case .error: onRetry()       // gọi lại API
        case .noFilteredResults:
              onResetAll()         // reset lại filter
        }
    }
}
