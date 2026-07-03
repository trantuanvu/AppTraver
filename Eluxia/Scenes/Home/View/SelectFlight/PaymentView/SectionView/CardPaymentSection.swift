

import SwiftUI

private struct RadioCircleCard: View {

    let isOn: Bool
    let ringColor: Color

    var body: some View {

        ZStack {

            Circle()
                .stroke(
                    isOn ? .white : Color(hex:"#3A6BB2"),
                    lineWidth:2
                )

            Circle()
                .fill(
                    isOn
                    ? Color(hex:"#3A6BB2")
                    : .white
                )
                .padding(3)

            if isOn {

                Circle()
                    .fill(.white)
                    .frame(width:15,height:15)
            }
        }
        .frame(width:20,height:20)
    }
}


struct CardPaymentSection: View {
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    @Environment(\.scenePhase) private var scenePhase   // ✅ để bắt app active/background

    var onTimeout: (() -> Void)? = nil

  //  @State private var isPaypalSelected: Bool = true
    private var isCardSelected: Bool {
        passengerVM.selectedPaymentGateway == .acleda
    }

    private var isKHQRSelected: Bool {
        passengerVM.selectedPaymentGateway == .acledaDeeplink
    }
    @State private var countdownTimer: Timer? = nil
    @State private var hasTriggeredTimeout: Bool = false

    private let corner: CGFloat = 16

    // 🔥 FIX: countdownString lấy trực tiếp từ passengerVM
    private var countdownString: String {
        let value = max(passengerVM.passengerPaymentRemainingSeconds, 0)
        let minutes = value / 60
        let seconds = value % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // ===== Header: Secure Payment + Countdown =====
            HStack(spacing: 6) {
                Image("protection")
                    .resizable()
                    .frame(width: 20, height: 20)

                Text("Secure payment")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: "#3F95DB"))

                Spacer(minLength: 8)

                HStack(spacing: 4) {
                    Image("clock_3")
                        .resizable()
                        .frame(width: 16, height: 16)

                    (
                        Text("Pay within ")
                            .foregroundColor(.black)
                        +
                        Text(countdownString)
                            .foregroundColor(Color(hex: "#DC2626"))
                    )
                    .font(.system(size: 14, weight: .regular))
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)

            Text("All card information is fully encrypted, secure and protected.")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color(hex: "#345091"))
                .padding(.horizontal, 16)

            Text("How do you want to pay?")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color(hex: "#1E293B"))
                .padding(.horizontal, 16)

            Spacer(minLength: 0)

            // ===== PayPal card =====

      
            VStack(spacing: 0) {

                paymentRow(
                    title: "ACLEDA MPGS",
                    isSelected: isCardSelected,
                    isLast: false
                ) {
                    passengerVM.selectedPaymentGateway = .acleda
                }

                Divider()
                    .background(Color(hex:"#E5E7EB"))

                khqrPaymentRow(
                    title: "ACLEDA PAY / KHQR",
                    isSelected: isKHQRSelected
                ) {
                    passengerVM.selectedPaymentGateway = .acledaDeeplink
                }
            }
            .padding(.top,8)
            
            
            
            .frame(maxWidth: .infinity)
            .frame(minHeight: 106)
        }
        .frame(maxWidth: .infinity)
        
        .background(Color.white)
        .clipShape(
            RoundedRectangle(cornerRadius: corner)
        )
       // .cornerRadius(corner)
        .overlay(
            RoundedRectangle(cornerRadius: corner)
                .stroke(Color(hex: "#E5E7EB"), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.12), radius: 20, x: 0, y: 8)

        // MARK: - LIFECYCLE

        .onAppear {
            hasTriggeredTimeout = false
            invalidateTimer()

            // 🔥 FIX: sync countdown trực tiếp từ VM
            passengerVM.refreshPassengerPaymentRemainingUsingServerExpiry()
            startCountdownIfNeeded()
        }
        .onDisappear {
            invalidateTimer()
        }
        .onChange(of: scenePhase) { phase in
            if phase == .active {
                invalidateTimer()
                passengerVM.refreshPassengerPaymentRemainingUsingServerExpiry()
                startCountdownIfNeeded()
            }
        }
    }

    // MARK: - Helpers

    private func invalidateTimer() {
        countdownTimer?.invalidate()
        countdownTimer = nil
    }

    private func triggerTimeoutIfNeeded() {
        guard !hasTriggeredTimeout else { return }
        hasTriggeredTimeout = true
        onTimeout?()
    }
    

    private func paymentRow(
        title: String,
        isSelected: Bool,
        isLast: Bool,
        action: @escaping () -> Void
    ) -> some View {

        Button(action: action) {

            HStack(spacing: 16) {

                Image("visaCard")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 46, height: 36)

                VStack(alignment: .leading, spacing: 8) {

                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(
                            isSelected
                            ? .white
                            : Color(hex: "#1E293B")
                        )

                    HStack(spacing: 8) {

                        Image("acleda")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 22)

                        Image("visa")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 22)

                        Image("mastercard")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 22)

                        Image("jcb")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 22)

                        Image("paycredit")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 22)
                    }
                }

                Spacer()

                RadioCircleCard(
                    isOn: isSelected,
                    ringColor: isSelected
                        ? .white
                        : Color(hex:"#9CA3AF")
                )
            }
            .padding(.horizontal,16)
            .frame(height:110)
            .frame(maxWidth:.infinity)
        }
        .buttonStyle(.plain)
        .background {

            if isLast {

                RoundedCorner(
                    radius: corner,
                    corners: [.bottomLeft, .bottomRight]
                )
                .fill(
                    isSelected
                    ? Color(hex:"#56699D")
                    : .white
                )

            } else {

                Rectangle()
                    .fill(
                        isSelected
                        ? Color(hex:"#56699D")
                        : .white
                    )
            }
        }
    }
    
    
    private func khqrPaymentRow(
        title: String,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {

        Button(action: action) {

            HStack(spacing: 16) {

                Image("acleda")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 50, height: 50)

                VStack(alignment: .leading, spacing: 6) {

                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(
                            isSelected
                            ? .white
                            : Color(hex: "#1E293B")
                        )

                    Text("AC Super App / Other Banks App")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(
                            isSelected
                            ? Color.white.opacity(0.9)
                            : Color(hex: "#71717A")
                        )
                        .lineLimit(1)
                        .minimumScaleFactor(0.9)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .layoutPriority(1)
               // Spacer()

                RadioCircleCard(
                    isOn: isSelected,
                    ringColor: isSelected
                        ? .white
                        : Color(hex:"#9CA3AF")
                )
            }
            .padding(.horizontal, 16)
            .frame(height: 110)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
        .background(
            RoundedCorner(
                radius: corner,
                corners: [.bottomLeft, .bottomRight]
            )
            .fill(
                isSelected
                ? Color(hex:"#56699D")
                : .white
            )
        )
    }
    

    // 🔥 FIX: timer giảm trực tiếp passengerVM.passengerPaymentRemainingSeconds
    private func startCountdownIfNeeded() {
        guard passengerVM.passengerPaymentRemainingSeconds > 0 else {
            triggerTimeoutIfNeeded()
            return
        }

        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if passengerVM.passengerPaymentRemainingSeconds > 0 {
                passengerVM.passengerPaymentRemainingSeconds -= 1
            }

            if passengerVM.passengerPaymentRemainingSeconds <= 0 {
                invalidateTimer()
                triggerTimeoutIfNeeded()
            }
        }

        if let timer = countdownTimer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }
}
