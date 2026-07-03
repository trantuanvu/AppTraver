

//  CancelBookingView.swift

import SwiftUI

struct CancelBookingView: View {
    @Binding var isPresented: Bool
    let bookingId: String

    @StateObject private var vm = CancelBookingViewModel()
    @EnvironmentObject var toastManager: ToastManager

    private let sidePadding: CGFloat = 20

    // safe-area bottom để chừa chỗ TabBar
    private var bottomSafeArea: CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }
            .first?.safeAreaInsets.bottom ?? 0
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            // Backdrop
            Color.black.opacity(0.75)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation { isPresented = false }
                }

            VStack(spacing: 16) {

                // MARK: - Handle + Header
                VStack(spacing: 10) {
                    Capsule()
                        .fill(Color(hex: "#7A85B9"))
                        .frame(width: 90, height: 4)
                        .padding(.top, 8)

                    ZStack {
                        Text("Cancel booking")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color(hex: "#0F1330"))

                        HStack {
                            Spacer()
                            Button {
                                withAnimation { isPresented = false }
                            } label: {
                                Image("cancel_flight")
                                    .resizable()
                                    .frame(width: 16, height: 16)
                                    .padding(8)
                            }
                        }
                        .padding(.horizontal, sidePadding)
                    }
                }

                // MARK: - Banner
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "info.circle")
                        .foregroundColor(Color(hex: "#F97316"))
                        .font(.system(size: 16))

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Cancellation Request")
                            .font(.system(size: 14, weight: .semibold))

                        Text("Your cancellation request will be sent to our admin team for processing. You will receive a confirmation once it's approved.")
                            .font(.system(size: 12,weight: .regular))
                    }
                    .foregroundColor(Color(hex: "#D97706"))
                }
                .padding(12)
                .background(Color(hex: "#FFFBEB"))
                .cornerRadius(8)
                .padding(.horizontal, sidePadding)

                if vm.isLoading {
                    Spacer()
                    ProgressView()
                    Spacer()

                } else if let header = vm.header {

                    // MARK: - CONTENT + BUTTONS (trong ScrollView để kéo được hết)
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 18) {

                            // Order ID
                            HStack {
                                Text("Order ID")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(hex: "#64748B"))
                                Spacer()
                                Text(header.bookingCode)
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(Color(hex: "#0F172A"))
                            }

                            // Title
                            Text("Select flight(s) to cancel")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(hex: "#0F172A"))

                            // Flights
                            ForEach($vm.flights) { $flight in
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Booking code: \(flight.bookingCode)")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(Color(hex: "#345091"))

                                    CancelFlightCardView(vm: vm, flight: $flight)
                                }
                            }

                            // Summary
                            CancelSummarySectionView(vm: vm)

                            // Reason
                            CancelReasonSectionView(vm: vm)

                            // MARK: - BUTTONS (nằm trong ScrollView nhưng padding giống ngoài)
                            VStack(spacing: 10) {
                                Button {
                                    withAnimation { isPresented = false }
                                } label: {
                                    Text("Keep booking")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(Color(hex: "#3A6BB2"))
                                        .frame(maxWidth: .infinity, minHeight: 44, maxHeight: 44)
                                        .background(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(Color(hex: "#3A6BB2"), lineWidth: 1)
                                        )
                                }

                                Button {
                                    print(">>> TAP BUTTON")

                                    handleSubmit()
                                    
                                } label: {
                                    Text("Submit cancellation request")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity, minHeight: 44, maxHeight: 44)
                                        .background(
                                            RoundedRectangle(cornerRadius: 12)

                                                .fill(vm.canSubmit ? Color(hex: "#EF4444") : Color(hex: "#EF4444").opacity(0.5))
                                        )
                                }
                                .disabled(!vm.canSubmit)
                            }
                            .padding(.top, 12)

                            // chừa đáy để kéo lên khỏi TabBar
                            Color.clear
                                .frame(height: bottomSafeArea + 140)
                        }
                        .padding(.horizontal, sidePadding)
                        .padding(.top, 4)
                    }

                } else if let err = vm.errorMessage {
                    Spacer()
                    Text(err)
                        .font(.system(size: 13))
                        .foregroundColor(.red)
                        .padding()
                    Spacer()
                }
            }
            .frame(maxWidth: .infinity, alignment: .top)
            .background(Color(hex: "#F2F3F8"))
            .cornerRadius(28, corners: [.topLeft, .topRight])
            .shadow(radius: 10)
            .frame(maxHeight: UIScreen.main.bounds.height * 0.95)
            .onAppear {
                Task { await vm.loadCancelData(bookingId: bookingId) }
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .animation(.easeInOut, value: isPresented)
        .overlay {
                  if vm.isSubmitting {
                      FullscreenLoadingView(message: "Submitting your cancellation...", subtitle: "")
                  }
              }
        .toast(manager: toastManager, position: .top)
        .simultaneousGesture(
                    TapGesture().onEnded { hideKeyboard() }
        )
    }
    
    
  func hideKeyboard() {
           UIApplication.shared.sendAction(
               #selector(UIResponder.resignFirstResponder),
               to: nil, from: nil, for: nil
           )
       }
    
    // MARK: - Actions
    private func handleSubmit() {
        print("Cancel Submit tapped")

        let result = vm.validateBeforeSubmit()

        switch result {
        case .ok:
            // ✅ Đủ passenger + reason → call API
            Task {
                let ok = await vm.submitCancellation()
                if ok {
                    withAnimation {
                        isPresented = false
                    }
                } else if let msg = vm.errorMessage {
                    toastManager.show(
                        type: .error,
                        title: "Cancellation failed",
                        message: msg,
                        duration: 5,
                        isError: true
                    )
                } else {
                    toastManager.show(
                        type: .error,
                        title: "Cancellation failed",
                        message: "Unable to submit cancellation request.",
                        duration: 5,
                        isError: true
                    )
                }
            }

        case .missingPassengers:
            toastManager.show(
                type: .error,
                title: "No passengers selected",
                message: "Please select at least one passenger to cancel this flight.",
                duration: 5,
                isError: true
            )

        case .missingReason:
            vm.showReasonError = true
            toastManager.show(
                type: .error,
                title: "Reason required",
                message: "Please select a reason for cancellation before submitting.",
                duration: 5,
                isError: true
            )
        }
    }

    
}



