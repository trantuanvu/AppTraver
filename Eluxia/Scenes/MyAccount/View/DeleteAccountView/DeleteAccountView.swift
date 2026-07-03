


import SwiftUI

struct DeleteAccountView: View {

    @EnvironmentObject var bookingRouter: BookingRouter
    @Environment(\.dismiss) private var dismiss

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

                        Image("delectedacout")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 100, height: 100)
                            .padding(.top, 20)

                        VStack(spacing: 8) {

                            Text("Are you sure?")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.black)

                            Text("Deleting your account is permanent. You will lose all your booking history and personal data immediately.")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "#0E2633"))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 12)
                        }

                        warningCard
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }

                bottomActions
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
            }
        }
        .navigationBarHidden(true)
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

private extension DeleteAccountView {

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

            Text("Delete account")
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

    var warningCard: some View {

        VStack(alignment: .leading, spacing: 16) {

            Text("WHAT HAPPENS?")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color(hex: "#DC2626"))

            Divider()
                .frame(height: 1)
                .overlay(Color(hex: "#FECACA"))

            HStack(alignment: .top, spacing: 12) {

                Image("avartar_delected")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)

                Text("Your profile, settings, and personal data will be permanently deleted.")
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: "#DC2626"))

                Spacer()
            }

            HStack(alignment: .top, spacing: 12) {

                Image("sche_delected")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)

                Text("You will lose access to your booking history and saved preferences.")
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: "#DC2626"))

                Spacer()
            }
        }
        .padding(16)
        .background(Color(hex: "#FEF2F2"))
        .cornerRadius(8)
    }

    var bottomActions: some View {

        VStack(spacing: 12) {

            Button {

                if !bookingRouter.path.isEmpty {
                    bookingRouter.path.removeLast()
                }

            } label: {

                Text("Keep my account")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color(hex: "#3A6BB2"))
                    .cornerRadius(12)
            }
            .buttonStyle(.plain)

            Button {

                bookingRouter.path.append(
                    .verifyDeleteAccount
                )

            } label: {

                Text("Continue")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: "#3A6BB2"))
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                Color(hex: "#3A6BB2"),
                                lineWidth: 1
                            )
                    )
            }
            .buttonStyle(.plain)
        }
    }
}
