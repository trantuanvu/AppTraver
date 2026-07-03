

import SwiftUI

struct PhoneNumberField<F: Hashable>: View {
    var code: String
    var flag: String?
    @Binding var number: String
    var error: String?
    var onTapCode: () -> Void
    var onBeginEditing: (() -> Void)? = nil

    // Focus từ parent (ContactInformationView)
    var focusTag: F? = nil
    var focusBinding: FocusState<F?>.Binding? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Label
            HStack {
                Text("Phone no.")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#0F1330"))
                Text("*")
                    .foregroundColor(Color(hex: "#EF4444"))
            }

            HStack(spacing: 8) {
                // Nút chọn code (mở sheet areaCode)
                Button(action: onTapCode) {
                    HStack(spacing: 6) {
                        FlagView(flag)
                        Text(verbatim: "(\(code))")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#0F1330"))

                        Image("chevron_down_in")
                            .resizable()
                            .frame(width: 16, height: 16)
                            .foregroundColor(Color(hex: "#A1A1AA"))
                    }
                    .frame(minWidth: 100)
                    .frame(height: 50)
                    .padding(.horizontal, 10)
                    .background(Color.white)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                error != nil ? Color(hex: "#EF4444")
                                             : Color(hex: "#D1D5DB"),
                                lineWidth: 1
                            )
                    )
                }

                // TextField nhập số điện thoại
                phoneTextField
            }

            if let error {
                Text(error)
                    .font(.system(size: 12))
                    .foregroundColor(Color(hex: "#EF4444"))
            }
        }
    }

    // MARK: - Phone TextField tách riêng (như bạn gợi ý)
    @ViewBuilder
    private var phoneTextField: some View {
        let base = TextField("Phone number", text: $number)
            .font(.system(size: 14))
            .padding(.horizontal, 12)
            .frame(height: 50)
            .background(Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        error != nil ? Color(hex: "#EF4444")
                                     : Color(hex: "#D1D5DB"),
                        lineWidth: 1
                    )
            )
            .foregroundColor(Color(hex: "#0F1330"))
            .tint(Color(hex: "#345091"))
            .keyboardType(.phonePad)
            .textContentType(.telephoneNumber)
            .submitLabel(.done)

        // Nếu parent truyền FocusState vào → gắn .focused để bật caret + keyboard
        if let focusBinding, let focusTag {
            base
                .focused(focusBinding, equals: focusTag)
                .simultaneousGesture(
                    TapGesture().onEnded {
                        // Giữ behavior cũ: báo parent để scroll khi user bắt đầu nhập
                        onBeginEditing?()
                    }
                )
        } else {
            // Không dùng FocusState, vẫn cho onBeginEditing chạy
            base
                .simultaneousGesture(
                    TapGesture().onEnded {
                        onBeginEditing?()
                    }
                )
        }
    }
}

