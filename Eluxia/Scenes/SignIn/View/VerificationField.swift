


import SwiftUI

enum CodeType: Int,CaseIterable {
    case four = 4
    case six = 6
    var stringValue: String { "\(rawValue) Digit" }
}

enum TypingState { case typing, valid, invalid }

enum TexFieldStyle: String, CaseIterable {
    case roundedBorder = "Rounded Border"
    case underlined = "Underlined"
}

struct VerificationField: View {
    var type: CodeType
    var style: TexFieldStyle = .roundedBorder
    @Binding var value: String
    var onChange: (String) async -> TypingState
    var resendColor: Color = Color(hex: "#F59E0B")

    @State private var state: TypingState = .typing
    @State private var invalidTrigger: Bool = false
    @FocusState private var isActive: Bool

    @State private var timeRemaining: Int = 60
    @State private var isTimerRunning = true
    @State private var timer: Timer?

    @Binding var forceInvalidTick: Bool       // ✅ sẽ dùng
    @Binding var clearTick: Bool              // ✅ sẽ dùng

    @EnvironmentObject var viewModel : SignInViewModel
    @EnvironmentObject var toastManager: ToastManager
    var onResend: () -> Void
    
    @Environment(\.scenePhase) private var scenePhase

    @State private var expiryDate: Date?

    var body: some View {
        VStack {
            HStack(spacing: style == .roundedBorder ? 6 : 10) {
           // HStack(spacing: style == .roundedBorder ? 12 : 14) {
                ForEach(0..<type.rawValue, id: \.self) { index in
                    CharacterView(index)
                }
            }
        
            .animation(.easeInOut(duration: 0.2), value: value)
            .animation(.easeInOut(duration: 0.2), value: isActive)
            .phaseAnimator([0,10,-10,10,-5,5,0], trigger: invalidTrigger, content: { content, offset in
                content.offset(x: offset)
            }, animation: { _ in .linear(duration: 0.06) })
            .compositingGroup()
            .background {
                TextField("", text: $value)
                    .focused($isActive)
                    .keyboardType(.numberPad)
                    .textContentType(.oneTimeCode)
                    .mask(alignment: .trailing) {
                        Rectangle().frame(width: 1, height: 1).opacity(0.01)
                    }
                  //  .allowsHitTesting(false)
            }
            .contentShape(.rect)
            .onTapGesture { isActive = true }

            // Khi user gõ
            .onChange(of: value) { _, newValue in
                value = String(newValue.prefix(type.rawValue))

                if value.count < type.rawValue {
                    state = .typing
                    return
                }

                // Đủ 6 số => khóa bàn phím, gọi onChange để parent enable nút,
                // nhưng KHÔNG set .valid ở đây (đợi API quyết định).
                isActive = false
                Task { @MainActor in
                   /* _ = await onChange(value) */     // bỏ state = resultState
                    let result = await onChange(value)
                      state = result
                }
            }
            
            .onChange(of: scenePhase) { _, phase in

                if phase == .active {

                    updateRemainingTime()
                }
            }

            // Resend countdown
            if isTimerRunning {
                HStack {
                    Text("Resend code in:")
                        .fontWeight(.regular)
                    Text(timeString(from: timeRemaining))
                        .fontWeight(.semibold)
                    
                }
                .foregroundColor(Color(hex:"#0E2633"))
                .font(.system(size: 14))
                .padding(.top, 8)
            } else {
                Text("Resend OTP code")
                    .foregroundColor(resendColor)
                    .font(.system(size: 16))
                    .fontWeight(.semibold)
                    .underline(true, color: resendColor)
                    .padding()
                    .onTapGesture {
              
                        resetLocalUI()
                        onResend()
                        
                    }
            }
        }
        .onAppear { startTimer() }
        .onDisappear { timer?.invalidate() }

        // ✅ Nhận tín hiệu “bắt buộc invalid” từ OTPView (API fail)
        .onChange(of: forceInvalidTick) { _, _ in
            state = .invalid
            invalidTrigger.toggle()  // run animation
        }

        // ✅ Nhận tín hiệu “clear” từ OTPView (nếu bạn muốn clear từ ngoài)
        .onChange(of: clearTick) { _, _ in
            value = ""
            state = .typing
            isActive = true
            startTimer()
        }

        // Toast error từ viewModel (giữ nguyên)
        .onChange(of: viewModel.state) { _, newState in
            switch newState {
            case .success:
                DispatchQueue.main.async { viewModel.state = .idle }
            case .error(let message):
                toastManager.show(type: .error, title: "Error!", message: message, isError: true)
                DispatchQueue.main.async { viewModel.state = .idle }
            default: break
            }
        }
 
    }
    
    func resetLocalUI() {
        value = ""
        state = .typing
        isActive = true
        startTimer()
    }

    // MARK: - Helpers
    func startTimer() {

        timer?.invalidate()

        expiryDate = Date().addingTimeInterval(60)

        updateRemainingTime()

        timer = Timer.scheduledTimer(
            withTimeInterval: 1,
            repeats: true
        ) { t in

            updateRemainingTime()

            if timeRemaining <= 0 {

                t.invalidate()
                isTimerRunning = false
            }
        }
    }
    
    private func updateRemainingTime() {

        guard let expiryDate else {

            timeRemaining = 0
            isTimerRunning = false
            return
        }

        let remaining = Int(
            expiryDate.timeIntervalSinceNow
        )

        if remaining > 0 {

            timeRemaining = remaining
            isTimerRunning = true

        } else {

            timeRemaining = 0
            isTimerRunning = false
        }
    }

    func timeString(from seconds:Int) -> String {
        let minutes = seconds / 60
        let seconds = seconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }


    @ViewBuilder
    func CharacterView(_ index: Int) -> some View {
        let isCurrent = isActive && value.count == index

        ZStack {
            // Border
            if style == .roundedBorder {
                RoundedRectangle(cornerRadius: 10)
                    .stroke(borderColor(index), lineWidth: 1.2)
            } else {
                Rectangle()
                    .fill(borderColor(index))
                    .frame(height: 1)
                    .frame(maxWidth: .infinity, alignment: .bottom)
            }

            // Text hoặc Caret
            if value.count > index {
                Text(string(index))
                    .font(.title2)
                    .fontWeight(.semibold)
            } else if isCurrent {
                CaretView()   // 👈 caret nháy
            }
        }
        .frame(width: style == .roundedBorder ? 54 : 42, height: 54)
        .background(Color.white)
        .cornerRadius(10)
    }

    
    

    func string(_ index: Int) -> String {
        if value.count > index {
            let startIndex = value.startIndex
            let stringValue = value.index(startIndex, offsetBy: index)
            return String(value[stringValue])
        }
        return ""
    }

    func borderColor(_ index: Int) -> Color {
        
        if isActive && value.count == index {
               return Color(hex: "#345091") // primary focus
           }
        
        switch state {
        case .typing:  return (value.count == index && isActive) ? .primary : .gray
        case .valid:   return .green
        case .invalid: return .red
        }
    }
}
