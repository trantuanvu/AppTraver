//
//  CabinClassSheetView.swift
//  Eluxia
//
//  Created by admin on 3/3/26.
//

import SwiftUI

struct CabinClassSheetView: View {
    @EnvironmentObject var homeVM: HomeViewModel
    @Binding var isPresented: Bool
    let sheetHeight: CGFloat = 400

    var onDone: ((String, String) -> Void)?

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                BackgroundOverlay(darkness: 0.35) { closeSheet() }

                VStack(spacing: 24) {
                    HandleBar().padding(.top, 15)
                    Text("Cabin class")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(Color(hex: "#0F1330"))

                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(cabinOptions.indices, id: \.self) { idx in
                            let option = cabinOptions[idx]
                            HStack {
                                Text(option.title)
                                    .foregroundColor(Color(hex: "#0F1330"))
                                    .font(.system(size: 16))
                                Spacer()
                                RadioBullet(isOn: homeVM.cabinClassCode == option.code)
                            }
                            .frame(height: 44)
                            .padding(.horizontal, 16)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                homeVM.cabinClass = option.title
                                homeVM.cabinClassCode = option.code
                            }

                            if idx < cabinOptions.count - 1 {
                                Divider().background(Color(hex: "#F4F4F5")).frame(height: 2).padding(.horizontal, 16)
                            }
                        }
                    }
                    .background(Color.white)
                    .cornerRadius(12)

                    Button(action: {
                        onDone?(homeVM.cabinClass, homeVM.cabinClassCode)
                        closeSheet()
                    }) {
                        Text("Done")
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .background(Color(hex: "#3A6BB2"))
                            .cornerRadius(12)
                    }
                    .padding(.top, 8)

                    Spacer().frame(height: geo.safeAreaInsets.bottom)
                }
                .padding(.horizontal, 20)
                .frame(height: min(sheetHeight, geo.size.height * 0.6))
                .background(Color(hex: "#ECF4FB"))
                .cornerRadius(28, corners: [.topLeft, .topRight])
            }
            .ignoresSafeArea(edges: .bottom)
        }
    }

    private func closeSheet() {
        withAnimation(.spring()) { isPresented = false }
    }

    private let cabinOptions: [TravelerView.Cabin] = [
        .init(code: "Y", title: "Economy"),
        .init(code: "S", title: "Premium Economy"),
        .init(code: "C", title: "Business"),
        .init(code: "F", title: "First Class")
    ]
}
