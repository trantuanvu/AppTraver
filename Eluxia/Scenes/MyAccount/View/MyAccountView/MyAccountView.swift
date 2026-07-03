




import SwiftUI

struct MyAccountView: View {

    @EnvironmentObject var accountRouter: AccountRouter
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    @EnvironmentObject var userSession: UserSession
    @EnvironmentObject var appRouter: AppRouter
    @EnvironmentObject var bookingRouter: BookingRouter
    @EnvironmentObject var viewModel: MyAccountViewModel
    @EnvironmentObject var deleteVM: DeleteAccountViewModel
    @EnvironmentObject var toastManager: ToastManager
    

    @State private var showLogoutConfirm = false

    var body: some View {

        contentView
            .id("ACCOUNT_STACK")
            .toolbar(.hidden, for: .navigationBar)

    }
}

private extension MyAccountView {

    var contentView: some View {

        ZStack {

            Image("mybooking_bk")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea(.container, edges: .bottom)

            VStack(spacing: 0) {

                Color.clear
                    .frame(height: topSafeArea() + 50)

                titleView

                accountContent

                Spacer(minLength: 120)
            }
            .padding(.horizontal, 24)

            LogoutConfirmSheet(
                isPresented: $showLogoutConfirm,
                onConfirm: {

                    viewModel.logout {

                        userSession.logout()

                        passengerVM.resetAll()

                        appRouter.state = .tutorial

                        showLogoutConfirm = false
                    }
                }
            )
        }
        
    }

    @ViewBuilder
    var titleView: some View {

        if userSession.isLoggedIn {

            Text("My account")
                .font(.system(size: 30, weight: .semibold))
                .foregroundColor(Color(hex: "#345091"))
                .padding(.bottom, 24)
                .padding(.top,20)

        } else {

            Text("Sign in/Sign up")
                .font(.system(size: 30, weight: .semibold))
                .foregroundColor(Color(hex: "#345091"))
                .padding(.bottom, 24)
                .padding(.top,20)
        }
    }

    @ViewBuilder
    var accountContent: some View {

        if userSession.isLoggedIn {

            MyAccountLoggedInView(

                onLogoutTap: {

                    withAnimation {
                        showLogoutConfirm = true
                    }
                },

                onEditProfileTap: {

                    print("🔥 TAP EDIT")

                    // Tạm disable navigation để test
                    bookingRouter.path.append(.myProfile)
                },

                onDeleteAccountTap: {

                    print("🔥 TAP DELETE")

                    // Tạm disable navigation để test
                    bookingRouter.path.append(.deleteAccount)
                   // deleteVM.requestDeleteOtp()
                }
            )
            .environmentObject(userSession)

        } else {

            MyAccountLoggedOutView {

                appRouter.state = .login(source: .account)
            }
        }
    }

    func topSafeArea() -> CGFloat {

        UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }
            .first?
            .safeAreaInsets.top ?? 0
    }
}
