

import SwiftUI

struct OnboardingPage: Identifiable {
    let id = UUID()
    let image: String
    let title: String
    let description: String
}

struct OnboardingView: View {
    @State private var selection = 0
    @AppStorage("hasSeenOnboarding") var hasSeenOnboarding: Bool = false
    @State private var progress: CGFloat = 0

    @EnvironmentObject var appRouter: AppRouter
    @EnvironmentObject var authVM: AuthChallengeViewModel

    let pages = [
        OnBoardingStep(image: "ultimateFlight", title: "Your Ultimate Flight Compation", description: "Nunc ac magna consectetur, iaculis ante a, efficitur sem. Suspendisse id dolor tincidunt,"),
        OnBoardingStep(image: "oneFlight", title: "Your All-in-One Flight Assistant", description: "Nunc ac magna consectetur, iaculis ante a, efficitur sem. Suspendisse id dolor tincidunt,"),
        OnBoardingStep(image: "airTravel", title: "SimpliFying Your Air Travel Experience", description: "Nunc ac magna consectetur, iaculis ante a, efficitur sem. Suspendisse id dolor tincidunt,"),
        OnBoardingStep(image: "journey", title: "Elevating Your Journey to New Heights", description: "Nunc ac magna consectetur, iaculis ante a, efficitur sem. Suspendisse id dolor tincidunt,")
    ]

    var body: some View {
        ZStack {

            // ================= MAIN ONBOARDING UI =================
            VStack {
                TabView(selection: $selection) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        VStack {
                            Image(pages[index].image)
                                .resizable()
                                .scaledToFit()
                                .padding(.top, 40)

                            Spacer()

                            Text(pages[index].title)
                                .font(.system(size: 24))
                                .fontWeight(.semibold)
                                .multilineTextAlignment(.center)
                                .foregroundColor(Color(hex: "#10232E"))
                                .padding(.horizontal, 52)
                                .padding(.top)
                                .lineLimit(2)

                            Spacer()
                            Spacer()
                            Spacer()
                        }
                        .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .onChange(of: selection) { _, _ in
                    updateProgress()
                }
                .clipped()

                Spacer()

                // ================= PAGE INDICATOR =================
                HStack {
                    ForEach(0..<pages.count, id: \.self) { i in
                        Capsule()
                            .fill(Color(hex: "#3A6BB2"))
                            .frame(
                                width: i == selection ? 50 : 10,
                                height: i == selection ? 12 : 10
                            )
                            .opacity(i == selection ? 1 : 0.5)
                            .animation(.easeInOut(duration: 0.3), value: selection)
                    }
                }

                Spacer()
                Spacer()
                Spacer()
                Spacer()
                Spacer()
                Spacer()
                Spacer()
                Spacer()
                Spacer()

                // ================= ACTION BUTTONS =================
                if selection == pages.count - 1 {

                    Button {

                        completeOnboarding()
                        
                    } label: {
                        Text("Continue")
                            .foregroundColor(.white)
                            .fontWeight(.semibold)
                            .font(.system(size: 16))
                            .frame(maxWidth: .infinity)   // 🔥 FIX responsive
                            .frame(height: 50)
                            .contentShape(Rectangle())
                    }
                    .frame(width: 360, height: 50)
                    .background(Color(hex: "#3A6BB2"))
                    .cornerRadius(12)
                    .padding(.top, 10)
                    .buttonStyle(.plain)

                } else {

                    HStack {
                        Button {
                           
                            completeOnboarding()
                            
                        } label: {
                            Text("Skip")
                                .font(.system(size: 16))
                                .fontWeight(.semibold)
                                .foregroundColor(Color(hex: "#3F95DB"))
                                .padding(.vertical, 8)       // 🔥 tăng tap area
                                .contentShape(Rectangle())
                        }

                        Spacer()

                        Button {
                            if selection < pages.count - 1 {
                                withAnimation {
                                    selection += 1
                                }
                            }
                        } label: {
                            CircularProgress(progress: $progress)
                        }
                        .frame(width: 50, height: 50)
                    }
                    .padding(.horizontal, 30)
                }

                Spacer()
                Spacer()
                Spacer()
            }
            .onAppear {
                updateProgress()
            }

            // ================= GLOBAL LOADING OVERLAY =================
            if authVM.isLoading {
                FullscreenLoadingView(
                    message: authVM.statusMessage,
                    subtitle: "This will only take a moment"
                )
                .transition(.opacity)
                .zIndex(9999)
            }
        }
    }

    private func updateProgress() {
        withAnimation {
            progress = CGFloat(selection + 1) / CGFloat(pages.count)
        }
    }
    
    private func completeOnboarding() {
        Task {
            await authVM.runFirstInstallFlowIfNeeded()
            hasSeenOnboarding = true
            appRouter.state = .home
        }
    }

}

struct CircularProgress: View {
    @Binding var progress: CGFloat

    var body: some View {
        Image(systemName: "arrow.right")
            .font(.system(size: 35))
            .foregroundColor(.white)
            .frame(width: 50, height: 50)
            .background(Color(hex: "#F59E0B"))
            .clipShape(Circle())
            .padding(3)
            .background(
                Circle()
                    .strokeBorder(Color.gray.opacity(0.2), lineWidth: 2)
            )
            .background(
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Color(hex: "#F59E0B"), lineWidth: 2)
                    .rotationEffect(.degrees(-90))
            )
    }
}
