


import SwiftUI

struct CancelReasonSectionView: View {
    @ObservedObject var vm: CancelBookingViewModel
    @State private var isDropdownOpen: Bool = false

    @FocusState private var isCustomReasonFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Cancellation reason *")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color(hex: "#0F172A"))

            // Dropdown
            VStack(spacing: 0) {
                Button {
                    withAnimation { isDropdownOpen.toggle() }
                } label: {
                    HStack {
                        Text(vm.selectedReason?.title ?? "Select a reason")
                            .foregroundColor(vm.selectedReason == nil
                                             ? Color(hex: "#94A3B8")
                                             : Color(hex: "#0F172A"))
                        Spacer()
                        Image(systemName: isDropdownOpen ? "chevron.up" : "chevron.down")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#64748B"))
                    }
                    .padding(.horizontal, 12)
                    .frame(height: 44)
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(vm.showReasonError ? Color.red : Color(hex: "#E2E8F0"), lineWidth: 1)
                    )
                    .cornerRadius(10)
                }
                .buttonStyle(.plain)

                if isDropdownOpen {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(vm.reasonOptions) { reason in
                            Button {
                                vm.selectedReason = reason
                                withAnimation { isDropdownOpen = false }
                            } label: {
                                HStack {
                                    Text(reason.title)
                                        .font(.system(size: 13))
                                        .foregroundColor(Color(hex: "#0F172A"))
                                    Spacer()
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .background(
                                    vm.selectedReason == reason
                                    ? Color(hex: "#EBF0F7")
                                    : Color.white
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color(hex: "#E2E8F0"), lineWidth: 1)
                    )
                    .cornerRadius(10)
                }
            }

            if vm.showReasonError && !vm.isReasonValid {
                Text("Reasons must not be empty")
                    .font(.system(size: 12))
                    .foregroundColor(.red)
            }

            // 🔹 Ô nhập lý do “Other”
            if vm.selectedReason == .other {
                TextField("Tell us your reason",
                          text: $vm.customReason,
                          axis: .vertical)
                    .lineLimit(3...5)
                    .padding(10)
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color(hex: "#E2E8F0"), lineWidth: 1)
                    )
                    .cornerRadius(10)
                    .font(.system(size: 14))
                    .focused($isCustomReasonFocused)
                    .tint(Color(hex: "#345091"))        // 👈 màu caret rõ ràng
                    .submitLabel(.done)
                    .onSubmit {
                        isCustomReasonFocused = false
                        dismissKeyboard()
                    }
            }

            // Note
            let noteColor = Color(hex: "#2563EB")
            (
                Text("Note: ")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(noteColor)
                +
                Text("The actual refund amount will be confirmed by our admin team after reviewing the cancellation policy with the airline.")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(noteColor)
            )
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(hex: "#EFF6FF"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color(hex: "#BFDBFE"), lineWidth: 1)
                    )
                    .shadow(color: Color(hex: "#1D4ED8").opacity(0.12),
                            radius: 8, x: 0, y: 4)
            )
        }
        // Khi chọn Other → auto focus
        .onChange(of: vm.selectedReason) { newValue in
            if newValue == .other {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    isCustomReasonFocused = true
                }
            } else {
                isCustomReasonFocused = false
            }
        }
    }

    private func dismissKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil, from: nil, for: nil
        )
    }
}
