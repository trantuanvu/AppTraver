



import SwiftUI

struct MyAccountLoggedInView: View {
    @EnvironmentObject var deleteVM: DeleteAccountViewModel
    @EnvironmentObject var userSession: UserSession
    var onLogoutTap: () -> Void
    var onEditProfileTap: () -> Void
    var onDeleteAccountTap: () -> Void
    
    @State private var safariItem: SafariItem?   // ✅ cần cái này

    var body: some View {
        VStack(spacing: 20) {

            // AVATAR
            VStack(spacing: 8) {
                Image("myaccout")
                    .resizable()
                    .frame(width: 72, height: 72)
                    .clipShape(Circle())

                Text(userSession.userName.isEmpty ? "—" : userSession.userName)
                    .font(.system(size: 18, weight: .semibold))

                Text(userSession.userEmail)
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: "#71717A"))
            }
            .padding(.bottom, 12)

            // MENU ITEMS
            VStack(spacing: 14) {
                
                // EDIT PROFILE
//                               AccountMenuItem(
//                                   icon: "person_edit",
//                                   title: "Edit profile"
//                               ) {
//                                   onEditProfileTap()
//                               }

                AccountMenuItem(icon: "tern", title: "Term of Service") {
                   // openSafari("https://stg.eluxia.org/en/terms-of-use?currency=USD")
                    openSafari("https://kfly9.com/en/terms-of-use?currency=USD")
                }

                AccountMenuItem(icon: "lock_user", title: "Privacy Policy") {
                    //openSafari("https://stg.eluxia.org/en/privacy-policy?currency=USD")
                    openSafari("https://kfly9.com/en/privacy-policy?currency=USD")
                }
            }

            // LOGOUT
            Button {
                onLogoutTap()
            } label: {
                HStack {
                    Text("Log out")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(hex: "#3A6BB2"))
                    Spacer()
                    Image("logout")
                }
                .padding()
                .background(Color.white)
                .cornerRadius(14)
                .shadow(color: .black.opacity(0.2), radius: 10, y: 10)
            }
            
            // DELETE ACCOUNT
                       Button {
                           onDeleteAccountTap()
                       } label: {
                           HStack {

                               Text("Delete Account")
                                   .font(.system(size: 18, weight: .semibold))
                                   .foregroundColor(Color(hex: "#EF4444"))

                               Spacer()

                               Image(systemName: "chevron.right")
                                   .foregroundColor(Color(hex: "#71717A"))
                           }
                      
                           .padding()
                           .background(Color.white)
                           .cornerRadius(14)
                           .shadow(
                               color: .black.opacity(0.2),
                               radius: 12,
                               x: 10,
                               y: 10
                           )
                       }
            
            
            .padding(.top, 6)
        }
        // ✅ QUAN TRỌNG: sheet phải nằm ở đây
        .sheet(item: $safariItem) { item in
            SafariOpenView(url: item.url)
                .ignoresSafeArea()
        }
    }

    // ✅ THÊM HÀM NÀY VÀO TRONG STRUCT
    private func openSafari(_ link: String) {
        guard let url = URL(string: link) else { return }
        safariItem = SafariItem(url: url)
    }
}
