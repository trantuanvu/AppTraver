//
//  PassengerSheetView.swift
//  Eluxia
//
//  Created by admin on 3/3/26.
//

import SwiftUI

struct PassengerSheetView: View {
    @EnvironmentObject var homeVM: HomeViewModel
    @Binding var isPresented: Bool
    @State private var activeIndex: Int = 0
    let sheetHeight: CGFloat = 400

    var onDone: ((Int, Int, Int) -> Void)?

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                BackgroundOverlay(darkness: 0.35) { closeSheet() }

                VStack(spacing: 16) {
                    HandleBar().padding(.top, 8)
                    Text("Passengers")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(Color(hex: "#0F1330"))

                    HStack(spacing: 16) {
                        ForEach([0,1,2], id: \.self) { index in
                            let item = topItems[index]
                            TravelerTopItemCard(
                                imageName: item.image,
                                title: "\(valueForTopIndex(index)) \(item.label)",
                                subtitle: item.subtitle,
                                isActive: activeIndex == index
                            )
                            .onTapGesture {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    activeIndex = index
                                }
                            }
                        }
                    }
                    .animation(.easeInOut, value: activeIndex)
                    .frame(maxWidth: .infinity)
                    .fixedSize(horizontal: false, vertical: true)

                    TravelerPickerView(
                        adults: $homeVM.adults,
                        children: $homeVM.children,
                        infants: $homeVM.infants,
                        activeIndex: $activeIndex
                    )

                    Button(action: {
                        onDone?(homeVM.adults, homeVM.children, homeVM.infants)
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

    private func valueForTopIndex(_ index: Int) -> Int {
        switch index {
        case 0: return homeVM.adults
        case 1: return homeVM.children
        case 2: return homeVM.infants
        default: return 0
        }
    }

    private func closeSheet() {
        withAnimation(.spring()) { isPresented = false }
    }

    private let topItems: [TravelerView.TopItem] = [
        .init(image: "adults", label: "Adults", subtitle: "> 12 Years"),
        .init(image: "children", label: "Children", subtitle: "2-11 Years"),
        .init(image: "infant", label: "Infant", subtitle: "< 2 Years")
    ]
}
