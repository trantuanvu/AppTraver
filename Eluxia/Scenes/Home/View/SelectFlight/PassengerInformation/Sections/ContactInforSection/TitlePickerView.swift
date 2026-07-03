//
//import SwiftUI
//
//struct TitlePickerView: View {
//    @EnvironmentObject var passengerVM: PassengerInfoViewModel
//    @State private var tempSelected: String = ""
//
//    // MARK: - Chọn list title theo context + loại passenger
//    private var titles: [String] {
//        switch passengerVM.titleReturnSheet {
//
//        case .contactInfo:
//            // 👉 Contact luôn là người lớn
//            return ["Mr.", "Mrs.", "Ms."]
//
//        case .passengerInfo:
//            // 👉 Đang chỉnh passenger cụ thể
//            if let slot = passengerVM.editingSlot {
//                switch passengerVM.kind(for: slot) {
//                case .adult:
//                    return ["Mr.", "Mrs.", "Ms."]      // Adult
//                case .child, .infant:
//                    return ["Miss.", "Mstr."]          // Child / Infant
//                }
//            } else {
//                // Fallback nếu chưa set slot
//                return ["Mr.", "Mrs.", "Ms."]
//            }
//
//        default:
//            // Các sheet khác nếu có thêm sau này → coi như adult
//            return ["Mr.", "Mrs.", "Ms."]
//        }
//    }
//
//    var body: some View {
//        VStack(spacing: 0) {
//            Text("Title")
//                .font(.system(size: 20, weight: .semibold))
//                .foregroundColor(Color(hex: "#0F1330"))
//                .padding(.top, 8)
//
//            VStack(spacing: 0) {
//                ForEach(titles, id: \.self) { option in
//                    HStack {
//                        Text(option)
//                            .foregroundColor(Color(hex: "#0F1330"))
//                            .font(.system(size: 14, weight: .medium))
//
//                        Spacer()
//
//                        ZStack {
//                            Circle()
//                                .stroke(Color(hex: "#7A85B9"), lineWidth: 2)
//                                .frame(width: 18, height: 18)
//
//                            if isSelected(option) {
//                                Circle()
//                                    .fill(Color(hex: "#345091"))
//                                    .frame(width: 12, height: 12)
//                            }
//                        }
//                    }
//                    .frame(height: 48)
//                    .padding(.horizontal, 20)
//                    .contentShape(Rectangle())
//                    .onTapGesture {
//                        withAnimation {
//                            tempSelected = option
//                        }
//                    }
//
//                    if option != titles.last {
//                        Rectangle()
//                            .fill(Color(hex: "#F4F4F5"))
//                            .frame(height: 1)
//                            .padding(.leading, 20)
//                    }
//                }
//            }
//            .background(Color.white)
//            .cornerRadius(12)
//            .padding(.horizontal, 20)
//            .padding(.top, 16)
//
//            Button {
//                if !tempSelected.isEmpty {
//                    passengerVM.model.title = tempSelected
//                }
//                // Quay về đúng sheet gọi Title
//                passengerVM.activeSheet = passengerVM.titleReturnSheet
//            } label: {
//                Text("Done")
//                    .foregroundColor(.white)
//                    .frame(maxWidth: .infinity)
//                    .frame(height: 50)
//                    .background(Color(hex: "#345091"))
//                    .cornerRadius(12)
//            }
//            .padding(.horizontal, 20)
//            .padding(.top, 16)
//            .padding(.bottom, 30)
//        }
//        .onAppear {
//            // Sync lại title hiện tại vào tempSelected, có normalize cho "Mr"/"Mr."
//            let current = passengerVM.model.title.trimmingCharacters(in: .whitespacesAndNewlines)
//
//            if current.isEmpty {
//                tempSelected = titles.first ?? ""
//            } else if let match = titles.first(where: {
//                normalizeDisplay($0) == normalizeDisplay(current)
//            }) {
//                tempSelected = match
//            } else {
//                tempSelected = current
//            }
//        }
//    }
//
//    // MARK: - Helpers
//
//    private func normalizeDisplay(_ raw: String) -> String {
//        raw.trimmingCharacters(in: .whitespacesAndNewlines)
//            .replacingOccurrences(of: ".", with: "")
//    }
//
//    private func isSelected(_ option: String) -> Bool {
//        normalizeDisplay(option) == normalizeDisplay(tempSelected)
//    }
//}




import SwiftUI

struct TitlePickerView: View {
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    @EnvironmentObject var userSession: UserSession
    @State private var tempSelected: String = ""

    // MARK: - Binding đúng chỗ (Contact vs Passenger)
    private var titleBinding: Binding<String> {
        switch passengerVM.titleReturnSheet {
        case .contactInfo:
            // Contact form
            return Binding(
                get: { passengerVM.model.title },
                set: { passengerVM.model.title = $0 }
            )

        case .passengerInfo:
            // Passenger form
            return Binding(
                get: { passengerVM.passengerModel.title },
                set: { passengerVM.passengerModel.title = $0 }
            )

        default:
            // Fallback: coi như contact
            return Binding(
                get: { passengerVM.model.title },
                set: { passengerVM.model.title = $0 }
            )
        }
    }

    // MARK: - Titles theo context + loại passenger
    private var titles: [String] {
        switch passengerVM.titleReturnSheet {
        case .contactInfo:
            // Contact luôn coi là adult
            return ["Mr.", "Mrs.", "Ms."]

        case .passengerInfo:
            if let slot = passengerVM.editingSlot {
                switch passengerVM.kind(for: slot) {
                case .adult:
                    return ["Mr.", "Mrs.", "Ms."]
                case .child, .infant:
                    return ["Miss.", "Mstr."]
                }
            }
            // Nếu chưa có slot thì fallback adult
            return ["Mr.", "Mrs.", "Ms."]

        default:
            return ["Mr.", "Mrs.", "Ms."]
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            Text("Title")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color(hex: "#0F1330"))
                .padding(.top, 8)

            VStack(spacing: 0) {
                ForEach(titles, id: \.self) { option in
                    HStack {
                        Text(option)
                            .foregroundColor(Color(hex: "#0F1330"))
                            .font(.system(size: 14, weight: .medium))

                        Spacer()

                        ZStack {
                            Circle()
                                .stroke(Color(hex: "#7A85B9"), lineWidth: 2)
                                .frame(width: 18, height: 18)

                            if isSelected(option) {
                                Circle()
                                    .fill(Color(hex: "#345091"))
                                    .frame(width: 12, height: 12)
                            }
                        }
                    }
                    .frame(height: 48)
                    .padding(.horizontal, 20)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        withAnimation {
                            tempSelected = option
                        }
                    }

                    if option != titles.last {
                        Rectangle()
                            .fill(Color(hex: "#F4F4F5"))
                            .frame(height: 1)
                            .padding(.leading, 20)
                    }
                }
            }
            .background(Color.white)
            .cornerRadius(12)
            .padding(.horizontal, 20)
            .padding(.top, 16)

            Button {
                if !tempSelected.isEmpty {
                    // ✅ Ghi đúng chỗ (contact hoặc passenger)
                    titleBinding.wrappedValue = tempSelected
                }
                
                // add New logic
                let target = passengerVM.titleReturnSheet
                
                // 🔥 FIX CHUẨN
                   if !userSession.isLoggedIn {
                       // guest → KHÔNG override flow
                       passengerVM.activeSheet = target
                   } else {
                       passengerVM.activeSheet = target
                   }
                
                // Quay về đúng sheet gọi Title
               // passengerVM.activeSheet = passengerVM.titleReturnSheet
                
            } label: {
                Text("Done")
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color(hex: "#345091"))
                    .cornerRadius(12)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 30)
        }
        .onAppear {
            // ✅ Lấy title hiện tại từ binding đúng context
            let current = titleBinding.wrappedValue.trimmingCharacters(in: .whitespacesAndNewlines)

            if current.isEmpty {
                tempSelected = titles.first ?? ""
            } else if let match = titles.first(where: {
                normalizeDisplay($0) == normalizeDisplay(current)
            }) {
                tempSelected = match
            } else {
                tempSelected = current
            }
            
           
        }
    }

    // MARK: - Helpers

    /// Bỏ dấu chấm và space để so "Mr" với "Mr."
    private func normalizeDisplay(_ raw: String) -> String {
        raw.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ".", with: "")
    }

    private func isSelected(_ option: String) -> Bool {
        normalizeDisplay(option) == normalizeDisplay(tempSelected)
    }
}
