import SwiftUI

struct TravelerView: View {
    @EnvironmentObject private var homeVM: HomeViewModel
    @Binding private var isPresented: Bool
    @State private var activePassengerIndex: Int = 0

    private let sheetHeightRatio: CGFloat = 0.74
    private let topItems: [TopItem] = [
        .init(image: "adults", label: "Adults", subtitle: "> 12 Years"),
        .init(image: "children", label: "Children", subtitle: "2-11 Years"),
        .init(image: "infant", label: "Infant", subtitle: "< 2 Years")
    ]
    private let cabinOptions: [Cabin] = [
        .init(code: "Y", title: "Economy"),
        .init(code: "S", title: "Premium Economy"),
        .init(code: "C", title: "Business"),
        .init(code: "F", title: "First Class")
    ]

    init(isPresented: Binding<Bool>) {
        self._isPresented = isPresented
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                BackgroundOverlay(darkness: 0.35) {
                    closeSheet()
                }

                VStack(spacing: 18) {
                    HandleBar()
                        .padding(.top, 10)

                    Text("Travelers")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(Color(hex: "#0F1330"))

                    HStack(spacing: 12) {
                        ForEach(Array(topItems.enumerated()), id: \.element.id) { index, item in
                            TravelerTopItemCard(
                                imageName: item.image,
                                title: "\(valueForTopIndex(index)) \(item.label)",
                                subtitle: item.subtitle,
                                isActive: activePassengerIndex == index
                            )
                            .onTapGesture {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                                    activePassengerIndex = index
                                }
                            }
                        }
                    }

                    TravelerPickerView(
                        adults: $homeVM.adults,
                        children: $homeVM.children,
                        infants: $homeVM.infants,
                        activeIndex: $activePassengerIndex
                    )

                    cabinSection

                    Button(action: closeSheet) {
                        Text("Done")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .background(Color(hex: "#3A6BB2"))
                            .cornerRadius(12)
                    }
                    .buttonStyle(.plain)

                    Spacer()
                        .frame(height: geometry.safeAreaInsets.bottom)
                }
                .padding(.horizontal, 20)
                .frame(maxWidth: .infinity)
                .frame(height: geometry.size.height * sheetHeightRatio)
                .background(Color(hex: "#ECF4FB"))
                .cornerRadius(28, corners: [.topLeft, .topRight])
            }
            .ignoresSafeArea(edges: .bottom)
        }
    }

    private var cabinSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Cabin class")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Color(hex: "#0F1330"))
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 8)

            ForEach(cabinOptions) { option in
                Button {
                    homeVM.cabinClass = option.title
                    homeVM.cabinClassCode = option.code
                } label: {
                    HStack {
                        Text(option.title)
                            .font(.system(size: 16))
                            .foregroundColor(Color(hex: "#0F1330"))

                        Spacer()

                        RadioBullet(isOn: homeVM.cabinClassCode == option.code)
                    }
                    .frame(height: 44)
                    .padding(.horizontal, 16)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if option.id != cabinOptions.last?.id {
                    Divider()
                        .background(Color(hex: "#F4F4F5"))
                        .padding(.horizontal, 16)
                }
            }
        }
        .background(Color.white)
        .cornerRadius(14)
    }

    private func valueForTopIndex(_ index: Int) -> Int {
        switch index {
        case 0:
            return homeVM.adults
        case 1:
            return homeVM.children
        case 2:
            return homeVM.infants
        default:
            return 0
        }
    }

    private func closeSheet() {
        withAnimation(.spring()) {
            isPresented = false
        }
    }
}

extension TravelerView {
    struct TopItem: Identifiable {
        let image: String
        let label: String
        let subtitle: String

        var id: String { label }
    }

    struct Cabin: Identifiable {
        let code: String
        let title: String

        var id: String { code }
    }
}

struct BackgroundOverlay: View {
    let darkness: Double
    let onTap: () -> Void

    var body: some View {
        Color.black
            .opacity(darkness)
            .ignoresSafeArea()
            .contentShape(Rectangle())
            .onTapGesture(perform: onTap)
    }
}

struct HandleBar: View {
    var body: some View {
        Capsule()
            .fill(Color(hex: "#CBD5E1"))
            .frame(width: 42, height: 5)
    }
}

struct RadioBullet: View {
    let isOn: Bool

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color(hex: "#3A6BB2"), lineWidth: 1.5)
                .frame(width: 20, height: 20)

            if isOn {
                Circle()
                    .fill(Color(hex: "#3A6BB2"))
                    .frame(width: 10, height: 10)
            }
        }
    }
}

struct TravelerTopItemCard: View {
    let imageName: String
    let title: String
    let subtitle: String
    let isActive: Bool

    var body: some View {
        VStack(spacing: 8) {
            Image(imageName)
                .resizable()
                .scaledToFit()
                .frame(width: 30, height: 30)

            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Color(hex: "#0F1330"))
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Text(subtitle)
                .font(.system(size: 11))
                .foregroundColor(Color(hex: "#71717A"))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 96)
        .padding(.horizontal, 6)
        .background(isActive ? Color(hex: "#DCEBFF") : Color.white)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isActive ? Color(hex: "#3A6BB2") : Color(hex: "#E5E7EB"), lineWidth: 1)
        )
        .cornerRadius(14)
    }
}

struct TravelerPickerView: View {
    @Binding var adults: Int
    @Binding var children: Int
    @Binding var infants: Int
    @Binding var activeIndex: Int

    var body: some View {
        VStack(spacing: 0) {
            counterRow(
                index: 0,
                title: "Adults",
                subtitle: "> 12 Years",
                value: adults,
                canDecrement: adults > 1
            )

            Divider().padding(.horizontal, 16)

            counterRow(
                index: 1,
                title: "Children",
                subtitle: "2-11 Years",
                value: children,
                canDecrement: children > 0
            )

            Divider().padding(.horizontal, 16)

            counterRow(
                index: 2,
                title: "Infants",
                subtitle: "< 2 Years",
                value: infants,
                canDecrement: infants > 0
            )
        }
        .background(Color.white)
        .cornerRadius(14)
    }

    private func counterRow(
        index: Int,
        title: String,
        subtitle: String,
        value: Int,
        canDecrement: Bool
    ) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color(hex: "#0F1330"))

                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundColor(Color(hex: "#71717A"))
            }

            Spacer()

            Button {
                decrement(index: index)
            } label: {
                Image(systemName: "minus")
                    .font(.system(size: 13, weight: .bold))
                    .frame(width: 30, height: 30)
                    .foregroundColor(canDecrement ? Color(hex: "#3A6BB2") : Color(hex: "#A1A1AA"))
                    .background(Color(hex: "#ECF4FB"))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .disabled(!canDecrement)

            Text("\(value)")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Color(hex: "#0F1330"))
                .frame(width: 24)

            Button {
                increment(index: index)
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 13, weight: .bold))
                    .frame(width: 30, height: 30)
                    .foregroundColor(Color(hex: "#3A6BB2"))
                    .background(Color(hex: "#ECF4FB"))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
        .frame(height: 56)
        .padding(.horizontal, 16)
        .background(activeIndex == index ? Color(hex: "#F8FBFF") : Color.white)
        .contentShape(Rectangle())
        .onTapGesture {
            activeIndex = index
        }
    }

    private func increment(index: Int) {
        switch index {
        case 0:
            adults += 1
        case 1:
            children += 1
        case 2:
            infants += 1
        default:
            return
        }
    }

    private func decrement(index: Int) {
        switch index {
        case 0:
            adults = max(1, adults - 1)
        case 1:
            children = max(0, children - 1)
        case 2:
            infants = max(0, infants - 1)
        default:
            return
        }
    }
}
