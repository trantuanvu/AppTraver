

import SwiftUI

struct BookingConfirmationSheetView: View {
    @Binding var isPresented: Bool
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    @EnvironmentObject var bookingConfirmationVM: BookingConfirmationViewModel

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {

                // (Optional) Background mờ phía sau sheet
                Color.black.opacity(0.3)
                    .ignoresSafeArea()

                // SHEET
                VStack(spacing: 0) {

                    // --- Grab bar nhỏ cho đẹp (có thể bỏ) ---
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.gray.opacity(0.4))
                        .frame(width: 40, height: 4)
                        .padding(.top, 8)

                    // --- HEADER: Close + Title ---
                    HStack {
                        Button(action: {
                            withAnimation {
                                isPresented = false
                            }
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .resizable()
                                .frame(width: 20, height: 20)
                                .foregroundColor(.gray)
                        }

                        Spacer()

                        Text("Booking Confirmation")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(Color(hex: "#1E293B"))

                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 64)
                    .padding(.bottom, 12)

                    Divider()

                    // --- SCROLLABLE CONTENT ---
                    ScrollView(showsIndicators: true) {
                        VStack(spacing: 16) {

                            // 1. Message section
                            if let status = passengerVM.confirmedBookingInfo?.bookingInfo?.bookingStatus {
                                MessageSectionView(status: status)
                            }
                            
                            // 2. Login booking list
                            LogInBookingListSectionView()

                            // 3. Booking + Contact info
                            if let contactInfo = passengerVM.confirmedBookingInfo?.contactInfo,
                               let bookingInfo = passengerVM.confirmedBookingInfo?.bookingInfo {
                                BookingContactInfoSectionView(
                                    contactInfo: contactInfo,
                                    bookingInfo: bookingInfo
                                )
                            }

                            // 4. Payment details
                            if let paymentInfo = passengerVM.confirmedBookingInfo?.paymentInfo {
                                PaymentDetailsSectionView(paymentInfo: paymentInfo)
                            }

                            // 5. Flight summary title
                            SectionBookingTitleView(title: "Flight Summary")

                            
                            // 6. Flight summary list
                            if let summaries = passengerVM.confirmedBookingInfo?.flightSummary {
                                ForEach(summaries.indices, id: \.self) { idx in
                                    FlightSummaryItemView(
                                        summary: summaries[idx],
                                        index: idx,                      // 👈 số thứ tự Flight
                                        onViewDetails: {
                                            // TODO: handle view details cho flight summaries[idx]
                                        }
                                    )
                                }
                            }

                            
                            // 7. Flight summary title
                            SectionBookingTitleView(title: "Passenger information")
                            ForEach((passengerVM.confirmedBookingInfo?.passengers!)!, id: \.name) { passenger in
                             PassengerInformationItemView(passenger: passenger)
                               }
                            // 7. Flight summary title
//                            SectionBookingTitleView(title: "Passenger information")
//
//                            if let passengers = passengerVM.confirmedBookingInfo?.passengers {
//                                ForEach(passengers, id: \.id) { passenger in
//                                    PassengerInformationItemView(passenger: passenger)
//                                }
//                            }

                            
                            // 8. Need help
                            if let priceDetail = passengerVM.confirmedBookingInfo?.bookingPriceDetail {
                                PriceDetailsSection(
                                    priceSource: .bookingConfirmation(priceDetail)
                                )
                                .environmentObject(passengerVM)
                            }


                            // 9. Need help
                           // NeedHelpSectionView()
                        }
                        .padding(.horizontal, 20)   // 🔥 padding ngang ĐỒNG NHẤT
                        .padding(.top, 16)          // cách header 1 khoảng
                        .padding(.bottom, 24)       // chừa khoảng ở đáy cho đẹp
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(maxHeight: geo.size.height * 0.95, alignment: .top) // sheet cao tối đa 90% màn hình
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: -5)
            }
        }
        .ignoresSafeArea(edges: .all)
    }
}
