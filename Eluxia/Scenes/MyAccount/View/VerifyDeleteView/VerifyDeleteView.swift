//
//  VerifyDeleteView.swift
//  KFly
//
//  Created by admin on 13/6/26.
//

import SwiftUI



struct VerifyDeleteView: View {

    @EnvironmentObject var bookingRouter: BookingRouter
    @EnvironmentObject var deleteVM: DeleteAccountViewModel
    @EnvironmentObject var toastManager: ToastManager
    @EnvironmentObject var userSession: UserSession
    @EnvironmentObject var accountVM: MyAccountViewModel
    @EnvironmentObject var appRouter: AppRouter
    @EnvironmentObject var passengerVM: PassengerInfoViewModel

    @State private var otp: String = ""
    @State private var forceInvalidTick = false
    @State private var clearTick = false
    
  



    var body: some View {

        ZStack {
            DisableKeyboardAvoidance()

            Image("mybooking_bk")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea(.container, edges: .bottom)

            VStack(spacing: 0) {

                Color.clear
                    .frame(height: topSafeArea + 20)

                header

                ScrollView(showsIndicators: false) {

                    VStack(spacing: 24) {

                        Image("Illustration")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 200, height: 190)
                            .padding(.top, 20)

                        VStack(spacing: 8) {

                            Text("We've sent a 6-digit verification code to")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#0E2633"))
                                .multilineTextAlignment(.center)

                            Text(userSession.userEmail)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(hex: "#0E2633"))
                                .multilineTextAlignment(.center)
                        }

                        VerificationField(
                            type: .six,
                            style: .roundedBorder,
                            value: $otp,
                            onChange: { otp in
                                otp.count == 6 ? .valid : .typing
                            },
                            forceInvalidTick: $forceInvalidTick,
                            clearTick: $clearTick,
                            onResend: {

                                // TODO:
                                // call resend delete account otp
                                deleteVM.requestDeleteOtp()
                                print("RESEND DELETE OTP")
                            }
                        )
                        .padding(.top, 8)

                        Button {

                            verifyDeleteOTP()

                        } label: {

                            ZStack {

                                if deleteVM.isVerifyingOtp {

                                    HStack(spacing: 8) {

                                        CustomSpinner(
                                            size: 18,
                                            lineWidth: 2.5,
                                            color: .white
                                        )

                                        Text("Verifying...")
                                                          .font(.system(size: 16, weight: .semibold))
                                    }

                                } else {

                                    Text("Verify & Delete Permanently")
                                        .font(.system(size: 16, weight: .semibold))
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                        }
                        .disabled(otp.count != 6 || deleteVM.isVerifyingOtp)
                        .background(
                            deleteVM.isVerifyingOtp
                            ? Color(hex: "#A1A1AA")
                            : Color(hex: "#EF4444")
                                .opacity(
                                    otp.count == 6
                                    ? 1
                                    : 0.4
                                )
                        )
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .padding(.top, 8)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                }
            }
        }
        .onAppear {

            if deleteVM.state == .idle {

                deleteVM.requestDeleteOtp()
            }

            otp = ""
            forceInvalidTick = false
            clearTick.toggle()
        }
        

        
        .onChange(of: deleteVM.state) { _, state in
            
            print("🔥 STATE CHANGED:", state)


            
            switch state {

            case .success:

                if deleteVM.currentAction == .verifyOtp {

                    print("✅ DELETE ACCOUNT VERIFIED")

                    accountVM.logout {

                        userSession.logout()

                        passengerVM.resetAll()

                        bookingRouter.path.append(
                            .accountDeleted
                        )

                        deleteVM.state = .idle
                    }
                }

            case .error(let message):

                print("🔥 SHOW TOAST:", message)

                toastManager.show(
                    type: .error,
                    title: "Error!",
                    message: message,
                    isError: true
                )

                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.3
                ) {
                    deleteVM.state = .idle
                }

            default:
                break
            }
        }
        
        
        .contentShape(Rectangle())
        .onTapGesture {

            UIApplication.shared.sendAction(
                #selector(UIResponder.resignFirstResponder),
                to: nil,
                from: nil,
                for: nil
            )
        }
        .navigationBarHidden(true)
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .keyboardDismissOnTapBackground()
    }


    
    private func verifyDeleteOTP() {

        guard otp.count == 6 else {
            return
        }

        deleteVM.verifyDeleteOtp(
            otpCode: otp
        )
    }
    

    private var topSafeArea: CGFloat {

        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?
            .windows
            .first?
            .safeAreaInsets.top ?? 0
    }
    
    
}

private extension VerifyDeleteView {

    var header: some View {

        HStack {

            Button {

                if !bookingRouter.path.isEmpty {
                    bookingRouter.path.removeLast()
                }

            } label: {

                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color(hex: "#345091"))
                    .frame(width: 44, height: 44)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(hex: "#ECF4FB"))
                    )
            }

            Spacer()

            Text("Verify your email")
                .font(.system(size: 30, weight: .semibold))
                .foregroundColor(Color(hex: "#3A6BB2"))

            Spacer()

            Color.clear
                .frame(width: 44, height: 44)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 24)
    }
}
