import SwiftUI

struct FilterSheetContainer<Content: View>: View {
    @Binding var isPresented: Bool

    let title: String

    // NEW ACTIONS
    let leftActionTitle: String?
    let onLeftAction: (() -> Void)?

    let rightActionTitle: String?
    let onRightAction: (() -> Void)?

    // OLD RESET (default behavior)
    let onReset: (() -> Void)?

    let onDone: () -> Void
    let content: Content

    init(
        isPresented: Binding<Bool>,
        title: String,

        leftActionTitle: String? = nil,
        onLeftAction: (() -> Void)? = nil,

        rightActionTitle: String? = nil,
        onRightAction: (() -> Void)? = nil,

        onReset: (() -> Void)? = nil,

        onDone: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        self._isPresented = isPresented
        self.title = title

        self.leftActionTitle = leftActionTitle
        self.onLeftAction = onLeftAction

        self.rightActionTitle = rightActionTitle
        self.onRightAction = onRightAction

        self.onReset = onReset
        self.onDone = onDone
        self.content = content()
    }

    var body: some View {
        ZStack(alignment: .bottom) {

            Color.black.opacity(0.25)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture {
                    withAnimation { isPresented = false }
                }

            VStack(spacing: 0) {

                Capsule()
                    .fill(Color(hex: "#3F95DB"))
                    .frame(width: 100, height: 5)
                    .padding(.top, 10)

                // HEADER
                ZStack {
                    Text(title)
                        .font(.system(size: 18, weight: .semibold))

                    HStack {

                        // LEFT (ONLY IF PROVIDED)
                        if let leftActionTitle {
                            Button(leftActionTitle) {
                                onLeftAction?()
                            }
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#3A6BB2"))
                        }

                        Spacer()

                        // RIGHT PRIORITY: NEW → OLD RESET
                        if let rightActionTitle {
                            Button(rightActionTitle) {
                                onRightAction?()
                            }
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#3A6BB2"))
                        } else if onReset != nil {
                            Button("Reset") {
                                onReset?()
                            }
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#3A6BB2"))
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)

                ScrollView(showsIndicators: false) {
                    content
                        .padding(16)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 60, alignment: .top)
                        .background(Color.white)
                        .cornerRadius(12)
                        .padding(.horizontal, 12)
                        .padding(.top, 10)
                }
                .padding(.bottom, 8)

                Button {
                    onDone()
                    withAnimation { isPresented = false }
                } label: {
                    Text("Done")
                        .foregroundColor(.white)
                        .frame(height: 50)
                        .frame(maxWidth: .infinity)
                        .background(Color(hex: "#3A6BB2"))
                        .cornerRadius(12)
                        .padding(.horizontal)
                        .padding(.bottom, 30)
                        .padding(.vertical, 12)
                }
            }
            .background(Color(hex: "#ECF4FB"))
            .cornerRadius(24, corners: [.topLeft, .topRight])
            .padding(.top, 30)
            .fixedSize(horizontal: false, vertical: true)
        }
        .ignoresSafeArea(edges: .bottom)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}
