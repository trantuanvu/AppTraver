//
//
//
//
////
//import SwiftUI
//
//struct MyBookingsStatusSegment: View {
//
//    @Binding var selectedStatus: BookingStatus?
//    var onChange: ((BookingStatus?) -> Void)? = nil
//
//    private let pages: [[BookingStatus]] = [
//        [.processing, .booked, .confirm],
//        [.confirm, .completed, .cancelled]
//    ]
//
//    @State private var currentPage: Int = 0
//    @State private var localSelected: BookingStatus?
//
//    private var currentStatuses: [BookingStatus] {
//        pages[currentPage]
//    }
//
//    // MARK: - Helpers
//
//    private func select(_ status: BookingStatus) {
//        localSelected = status          // 🔥 UI đổi ngay
//        selectedStatus = status         // báo ra ngoài
//        onChange?(status)
//    }
//
//    
//    private func moveLeft() {
//        guard currentPage > 0 else { return }
//        currentPage -= 1
//    }
//
//    private func moveRight() {
//        guard currentPage < pages.count - 1 else { return }
//     //   withAnimation {
//            currentPage += 1
//      //  }
//    }
//
//    // MARK: - Body
//
//    var body: some View {
//        ZStack {
//            RoundedRectangle(cornerRadius: 12)
//                .fill(Color.white)
//                .overlay(
//                    RoundedRectangle(cornerRadius: 12)
//                        .stroke(Color(hex: "#EBEDF4"), lineWidth: 1)
//                )
//
//            ZStack {
//                HStack(spacing: 6) {
//                    ForEach(currentStatuses, id: \.self) { status in
//                        let isSelected = (localSelected == status)
//
//                        Button {
//                            select(status)
//                        } label: {
//                            Text(status.uiTitle)
//                                .font(.system(size: 14, weight: isSelected ? .semibold : .medium))
//                                .foregroundColor(isSelected ? Color(hex: "#345091") : Color(hex: "#7A85B9"))
//                                .frame(maxWidth: .infinity, minHeight: 36)
//                                .background(
//                                    RoundedRectangle(cornerRadius: 6)
//                                        .fill(isSelected ? Color(hex: "#F2F3F8") : .clear)
//                                )
//                        }
//                        .buttonStyle(.plain)
//                    }
//                }
//                .padding(.horizontal, 12)
//
//                HStack {
//                    Button(action: moveLeft) {
//                        Image("left_segment")
//                            .opacity(currentPage == 0 ? 0 : 1)
//                    }
//                    .disabled(currentPage == 0)
//
//                    Spacer()
//
//                    Button(action: moveRight) {
//                        Image("right_segment")
//                            .opacity(currentPage == pages.count - 1 ? 0 : 1)
//                    }
//                    .disabled(currentPage == pages.count - 1)
//                }
//                .padding(.horizontal, 6)
//            }
//        }
//        .frame(height: 40)
//        .onAppear {
//            localSelected = selectedStatus ?? .processing
//            selectedStatus = localSelected
//        }
//        .onChange(of: selectedStatus) { newValue in
//            // sync ngược nếu parent đổi
//            if localSelected != newValue {
//                localSelected = newValue
//            }
//        }
//    }
//}








//
//
//import SwiftUI
//
//struct MyBookingsStatusSegment: View {
//
//    @Binding var selectedStatus: BookingStatus?
//
//    private let statuses: [BookingStatus] = [
//        .processing,
//        .booked,
//        .confirm,
//        .completed,
//        .cancelled
//    ]
//
//    @Namespace private var animation
//
//    var body: some View {
//
//        ScrollView(.horizontal, showsIndicators: false) {
//
//            HStack(spacing: 12) {
//
//                ForEach(statuses, id: \.self) { status in
//
//                    let isSelected = selectedStatus == status
//
//                    Button {
//                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
//                            selectedStatus = status  // 🔥 FIX: đổi màu ngay
//                        }
//                    } label: {
//
//                        Text(status.uiTitle)
//                            .font(.system(size: 14, weight: .semibold))
//                            .foregroundColor(
//                                isSelected
//                                ? Color(hex: "#345091")
//                                : Color(hex: "#7A85B9")
//                            )
//                            .padding(.horizontal, 20)
//                            .frame(height: 36)
//                            .background(
//                                ZStack {
//                                    if isSelected {
//                                        RoundedRectangle(cornerRadius: 8)
//                                            .fill(Color(hex: "#EAF1FF"))
//                                            .matchedGeometryEffect(
//                                                id: "segmentBG",
//                                                in: animation
//                                            )
//                                    }
//                                }
//                            )
//                    }
//                    .buttonStyle(.plain)
//                }
//            }
//            .padding(.horizontal, 16)
//            .padding(.vertical, 6)
//        }
//        .background(
//            RoundedRectangle(cornerRadius: 12)
//                .fill(Color.white)
//                .shadow(color: .black.opacity(0.05), radius: 4)
//        )
//        .frame(height: 44)
//    }
//}












import SwiftUI

struct MyBookingsStatusSegment: View {

    @Binding var selectedStatus: BookingStatus

    private let statuses: [BookingStatus] = [
        .processing,
        .booked,
        .confirm,
        .completed,
        .cancelled
    ]

    @Namespace private var animation

    var body: some View {

        ScrollViewReader { proxy in

            ScrollView(.horizontal, showsIndicators: false) {

                HStack(spacing: 12) {

                    ForEach(statuses, id: \.self) { status in

                        let isSelected = selectedStatus == status

                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                selectedStatus = status
                            }
                        } label: {

                            Text(status.uiTitle)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(
                                    isSelected
                                    ? Color(hex: "#345091")
                                    : Color(hex: "#7A85B9")
                                )
                                .padding(.horizontal, 20)
                                .frame(height: 36)
                                .background(
                                    ZStack {
                                        if isSelected {
                                            RoundedRectangle(cornerRadius: 8)
                                                .fill(Color(hex: "#EAF1FF"))
                                                .matchedGeometryEffect(
                                                    id: "segmentBG",
                                                    in: animation
                                                )
                                        }
                                    }
                                )
                        }
                        .buttonStyle(.plain)
                        .id(status)   // 🔥 QUAN TRỌNG
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
            }
            .onChange(of: selectedStatus) { newValue in
                withAnimation(.easeInOut) {
                    proxy.scrollTo(newValue, anchor: .center)  // 🔥 auto scroll
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.05), radius: 4)
        )
        .frame(height: 44)
    }
}
