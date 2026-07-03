
import SwiftUI

struct PassengerHistoryListView: View {

    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    var onSelect: (PassengerHistoryItem) -> Void
    var onAddNew: () -> Void

    var body: some View {
        VStack(spacing: 0) {

            // HEADER
            Text("Passenger")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Color(hex: "#0E2633"))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .padding(.top,2)
                .background(Color(hex: "#ECF4FB"))

            // BODY (fills remaining space)
            VStack(spacing: 0) {

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {

                        VStack(spacing: 0) {
                            ForEach(passengerVM.passengerHistory) { item in

                                Button {
                                    onSelect(item)
                                } label: {
                                    HStack {
                                        Text(item.fullName)
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(Color(hex: "#0E2633"))

                                        Spacer()

                                        Image(systemName: "chevron.right")
                                            .foregroundColor(.black.opacity(0.5))
                                            .font(.system(size: 12, weight: .semibold))
                                    }
                                    .padding(.vertical, 12)
                                    .padding(.horizontal, 18)
                                    .contentShape(Rectangle())
                                }

                                Divider()
                            }
                        }
                        .background(Color.white)
                        .cornerRadius(12)
                        .padding(.horizontal, 20)
                        .padding(.top, 2)
                    }
                    .padding(.bottom, 8)
                }

                Spacer(minLength: 0)
            }

        }
        .background(Color(hex: "#ECF4FB"))
//        .onAppear {
//            Task {
//                await passengerVM.fetchPassengerHistory()
//            }
//        }

        // BUTTON FIXED
        .safeAreaInset(edge: .bottom) {
            VStack {
                Button {
                    onAddNew()
                } label: {
                    HStack(spacing: 8) {
                        Image("passenger_plus")
                            .resizable()
                            .frame(width: 16, height: 16)

                        Text("Add new passenger")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    .frame(height: 50)
                    .frame(maxWidth: .infinity)
                    .background(Color(hex: "#3A6BB2"))
                    .cornerRadius(12)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 16)
            }
            .background(Color(hex: "#ECF4FB"))
        }
    }
}
