





import SwiftUI

struct ContactInformationPaymentSection: View {
    @EnvironmentObject var passengerVM: PassengerInfoViewModel

    // Expand/collapse cục bộ trong View (KHÔNG đụng ViewModel)
    @State private var isExpanded: Bool = false
    private let corner: CGFloat = 16

    var body: some View {
        VStack(spacing: 0) {
            header
                .frame(height: 48)
                .contentShape(Rectangle())
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.2)) { isExpanded.toggle() }
                }

            if isExpanded {
                content
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(Color.white)
        .cornerRadius(corner)
        .overlay(
            RoundedRectangle(cornerRadius: corner)
                .stroke(Color(hex: "#E5E7EB"), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.10), radius: 12, x: 0, y: 6)
    }

    private var header: some View {
        HStack(spacing: 10) {
            Image("contact")
                .resizable()
                .frame(width: 20, height: 20)

            Text("Contact information")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color(hex: "#3F95DB"))

            Spacer()

            Image(isExpanded ? "chevron_down_p" : "chevron_up_p")
                .resizable()
                .frame(width: 24, height: 24)
        }
        .padding(.horizontal, 16)
    }

    private var content: some View {
        // ✅ Lấy từ summaryContact mới
        let c = passengerVM.summaryContact

        return VStack(alignment: .leading, spacing: 8) {
            if c == nil {
                Text("No contact data")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#3F95DB"))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
            } else {
                lineDot(title: "Name:", value: safeName(title: c?.title, first: c?.firstName, last: c?.lastName))
                lineDot(title: "Phone number:", value: safeJoin([c?.dialCode, c?.phoneNumber], sep: " "))
                lineDot(title: "Email:", value: c?.email ?? "")
            }
        }
        .padding(.vertical, 12)
        .padding(.bottom, 12)
    }

    private func lineDot(title: String, value: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Circle()
                .fill(Color.black)
                .frame(width: 6, height: 6)
                .padding(.top, 6)

            Text("\(title) \(value)")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(hex: "#0F1330"))
                .lineLimit(nil)
                .multilineTextAlignment(.leading)

            Spacer()
        }
        .padding(.horizontal, 16)
    }

    private func safeName(title: String?, first: String?, last: String?) -> String {
        let t = (title ?? "").trimmingCharacters(in: .whitespaces)
        let f = (first ?? "").trimmingCharacters(in: .whitespaces)
        let l = (last ?? "").trimmingCharacters(in: .whitespaces)
        let full = [t, f, l].filter { !$0.isEmpty }.joined(separator: " ")
        return full.isEmpty ? "-" : full.uppercased()
    }

    private func safeJoin(_ parts: [String?], sep: String) -> String {
        let vals = parts.compactMap { $0?.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        return vals.isEmpty ? "-" : vals.joined(separator: sep)
    }
}
