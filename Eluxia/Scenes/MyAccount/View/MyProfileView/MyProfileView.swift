
import SwiftUI

struct MyProfileView: View {
    @EnvironmentObject var appRouter: AppRouter
    @ObservedObject var viewModel: MyAccountViewModel
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    @State private var showPassword = false
    @FocusState private var focused: FocusField?
   // @Binding var path: [AccountRoute]
    @State private var showDisconnectAppleSheet = false
    @Environment(\.dismiss) var dismiss
   // @EnvironmentObject var accountRouter: AccountRouter
    @EnvironmentObject var bookingRouter: BookingRouter

    enum FocusField: Hashable {
        case first
        case last
        case phone
    }

    var body: some View {

        ZStack {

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

                        personalSection

                        accountSecuritySection

                        linkedAccountSection

                        saveButton
                    }
                  
                    .padding(.horizontal, 20)
                    .padding(.bottom, 80)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {

            if viewModel.firstName.isEmpty {
                viewModel.loadProfile()
            }
        }
        
        .overlay {

            if viewModel.isLoadingProfile ||
               viewModel.isDisconnectingApple {

                FullscreenLoadingView(
                    message:
                        viewModel.isDisconnectingApple
                        ? "Disconnecting Apple..."
                        : "Loading profile...",
                    subtitle: "Please wait a moment"
                )
                .ignoresSafeArea()
                .zIndex(9999)
            }
        }

        .allowsHitTesting(
            !viewModel.isLoadingProfile &&
            !viewModel.isDisconnectingApple
        )
        .overlay {

            DisconnectAppleSheet(

                isPresented: $showDisconnectAppleSheet

            ) {

                viewModel.disconnectApple()

            }
        }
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

private extension MyProfileView {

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

            Text("My profile")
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

private extension MyProfileView {

    var personalSection: some View {

        VStack(alignment: .leading, spacing: 16) {

            Text("Personal details")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.black)

            DropdownField(
                title: "Title",
                value: viewModel.title,
                error: nil
            ) {

                passengerVM.activeSheet = .titlePicker
            }

            HStack(alignment: .top, spacing: 12) {

                LabeledTextField(
                    title: "First name",
                    placeholder: "(Ex: JAMES)",
                    text: $viewModel.firstName,
                    isRequired: true,
                    focusTag: .first,
                    focusBinding: $focused
                )

                LabeledTextField(
                    title: "Last name",
                    placeholder: "(Ex: DOE)",
                    text: $viewModel.lastName,
                    isRequired: true,
                    focusTag: .last,
                    focusBinding: $focused
                )
            }

            PhoneNumberField(
                code: viewModel.areaCode,
                flag: nil,
                number: $viewModel.phoneNumber,
                error: nil,
                onTapCode: {
                    passengerVM.activeSheet = .areaCodePicker
                },
                focusTag: .phone,
                focusBinding: $focused
            )

            DropdownField(
                title: "Country",
                value: viewModel.country,
                error: nil
            ) {

                passengerVM.activeSheet =
                .nationalityPicker
            }
        }
    }
}


private extension MyProfileView {


    var accountSecuritySection: some View {

        VStack(alignment: .leading, spacing: 16) {

            Text("Account Security")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.black)

            // MARK: EMAIL
            VStack(alignment: .leading, spacing: 6) {

                Text("Linked email")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#0F1330"))

                Text(viewModel.email)
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: "#0F1330"))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 12)
                    .frame(height: 50)
                    .background(Color(hex: "#F3F4F6"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(hex: "#D1D5DB"), lineWidth: 1)
                    )
                    .cornerRadius(12)
            }

            // MARK: PASSWORD
            VStack(alignment: .leading, spacing: 6) {

                Text("Password")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#0F1330"))

                HStack {

                    // LEFT TEXT
                    Text(
                        viewModel.hasPassword
                        ? "Password is set"
                        : "Set password to protect your account"
                    )
                    .font(.system(size: 14))
                    .foregroundColor(
                        viewModel.hasPassword
                        ? Color(hex: "#0F1330")
                        : Color(hex: "#9CA3AF")
                    )

                    Spacer()

                    // RIGHT BUTTON (ONLY CONTROL)
                    Button {

                        // 🔥 TOGGLE STATE OR NAVIGATE
                        viewModel.hasPassword.toggle()

                    } label: {

                        Text(
                            viewModel.hasPassword
                            ? "Update"
                            : "Set"
                        )
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#3A6BB2"))
                        .padding(.horizontal, 16)
                        .frame(height: 36)
                       
                    }
                }
                .padding(.horizontal, 12)
                .frame(height: 50)
                .background(
                    viewModel.hasPassword
                    ? Color(hex: "#F3F4F6")   // UPDATE MODE
                    : Color.white             // SET MODE
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(hex: "#D1D5DB"), lineWidth: 1)
                )
                .cornerRadius(12)
            }
        }
    }
}


private extension MyProfileView {

    var linkedAccountSection: some View {

        VStack(alignment: .leading, spacing: 16) {

            Text("Linked Account")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.black)

            HStack {

                Image(systemName: "apple.logo")
                    .font(.system(size: 22))
                    .foregroundColor(.black)

                Text("Apple")
                    .font(.system(size: 14))
                    .foregroundColor(
                        Color(hex: "#0F1330")
                    )

                Spacer()

                Button {

                    if viewModel.hasAppleConnect {

                        // Disconnect Apple
                       // viewModel.disconnectApple()
                        showDisconnectAppleSheet = true


                    } else {

                        // Connect Apple
                    }

                } label: {

                    Text(
                        viewModel.hasAppleConnect
                        ? "Disconnect"
                        : "Connect"
                    )
                    .font(
                        .system(
                            size: 14,
                            weight: .semibold
                        )
                    )
                    .foregroundColor(
                        viewModel.hasAppleConnect
                        ? Color(hex: "#3A6BB2")
                        : .white
                    )
                    .padding(.horizontal, 16)
                    .frame(height: 36)
                    .background(
                        viewModel.hasAppleConnect
                        ? Color(hex: "#ECF4FB")
                        : Color(hex: "#3A6BB2")
                    )
                    .overlay(
                        RoundedRectangle(
                            cornerRadius: 8
                        )
                        .stroke(
                            Color(hex: "#3A6BB2"),
                            lineWidth: viewModel.hasAppleConnect ? 1 : 0
                        )
                    )
                    .cornerRadius(8)
                }
            }
            .padding(.horizontal, 12)
            .frame(height: 50)
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        Color(hex: "#D1D5DB"),
                        lineWidth: 1
                    )
            )
            .cornerRadius(12)
        }
    }
}

private extension MyProfileView {

    var saveButton: some View {

        Button {

        } label: {

            Text("Save")
                .font(
                    .system(
                        size: 14,
                        weight: .semibold
                    )
                )
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    Color(hex: "#3A6BB2")
                )
                .cornerRadius(12)
        }
        .padding(.top, 8)
    }
}
