


import SwiftUI

struct FareRuleTabView: View {
    let items: [FareRuleItem]
    var onDone: (() -> Void)? = nil

    // 🔧 NEW: lấy URL đầu tiên trong danh sách (đủ dùng cho case API trả URL)
    private var firstURL: URL? {
        items.compactMap { $0.url }.first
    }

    var body: some View {
        VStack(spacing: 16) {
            // 🔧 UPDATED: nếu có URL → mở WebView full thay vì list
            if let url = firstURL {
                InAppWebView(url: url)
                    .edgesIgnoringSafeArea(.bottom)
            } else {
                ScrollView {
                    if items.isEmpty {
                        // fallback không có dữ liệu
                        VStack(spacing: 8) {
                            Text("No fare rules available.")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, minHeight: 200)
                        .padding(.top, 20)
                    } else {
                        LazyVStack(alignment: .leading, spacing: 12) {
                            ForEach(items) { item in
                                FareRuleItemView(item: item)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 20)
                        .padding(.bottom, 60) // chừa chỗ cho nút Done
                    }
                }
            }

            // Done Button
//            Button(action: { onDone?() }) {
//                Text("Done")
//                    .font(.system(size: 16, weight: .semibold))
//                    .foregroundColor(.white)
//                    .frame(maxWidth: .infinity, minHeight: 50)
//                    .background(Color(hex: "#3A6BB2"))
//                    .cornerRadius(12)
//                    .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)
//            }
//            .padding(.horizontal, 16)
//            .padding(.bottom, 20)
        }
    }
}
