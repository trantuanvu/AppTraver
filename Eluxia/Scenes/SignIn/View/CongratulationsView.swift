


import SwiftUI
import SDWebImageSwiftUI

struct CongratulationsView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var viewModel: SignInViewModel
    @EnvironmentObject var appRouter: AppRouter
    @Binding var path: [RouterFlowSignIn]

    var body: some View {

        ZStack {

            Color.white.ignoresSafeArea()

            VStack(spacing: 0) {

                ZStack {
                    Text(viewModel.currentTitle)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(Color(hex: "#345091"))
                }

                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .padding(.top,10)

                VStack(spacing: 20) {

                    Spacer()

                    Image("congratulation")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 280, height: 200)

                    AnimatedTextView()

                    Text("Sign in successfully! Please wait, we will redirect you to homepage in a second.")
                        .font(.system(size: 16))
                        .fontWeight(.medium)
                        .foregroundColor(Color(hex: "#71717A"))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)

                    Spacer()

                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarHidden(true)
        .toolbar(.hidden, for: .navigationBar)

        
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {

                switch viewModel.successType {

//                case .newPassword:
//                    // 👉 quay về login password
//                    viewModel.email = ""
//                    viewModel.password = ""
//                    path.append(.signInwithPassword)
//                    path.removeAll()
                    
                case .newPassword:

                    viewModel.password = ""
                    viewModel.newpassword = ""
                    viewModel.confirmNewPassword = ""

                    // ✅ reset navigation stack
                    path.append(.signInwithPassword)
                    path.removeAll()

                    

                case .otp, .signInPassword:
                    appRouter.state = .home
                }
            }
        }
    }

}


struct AnimatedTextView: View {
    let text: String = "🎉 Congratulation 🎉"
    @State private var appear = [Bool]()
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(text.enumerated()), id: \.offset) { index, letter in
                Text(String(letter))
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(Color(hex: "#22C55E"))
                    .scaleEffect(appear.count > index && appear[index] ? 1 : 0.1)
                    .opacity(appear.count > index && appear[index] ? 1 : 0)
                    .animation(.spring(response: 0.4, dampingFraction: 0.5)
                               .delay(Double(index) * 0.05),
                               value: appear.count > index ? appear[index] : false)
            }
        }
        .onAppear {
            appear = Array(repeating: false, count: text.count)
            for i in text.indices {
                let delay = Double(text.distance(from: text.startIndex, to: i)) * 0.05
                DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                    appear[text.distance(from: text.startIndex, to: i)] = true
                }
            }
        }
    }
}

