



import SwiftUI

struct TimeOptionGrid: View {
    let options: [TimeOption]
    @Binding var selectedIDs: Set<String>

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(options) { option in
                Button {
                    if selectedIDs.contains(option.id) {
                        selectedIDs.remove(option.id)
                    } else {
                        selectedIDs.insert(option.id)
                    }
                } label: {
                    let isSelected = selectedIDs.contains(option.id)

                    VStack(spacing: 8) {
                        Image(option.imageName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 24, height: 24)
                            .padding(.top, 6)

                        Text(option.title)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "#0F1330"))
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .minimumScaleFactor(0.8)

                        Text(option.subtitle)
                            .font(.system(size: 13, weight: .regular))
                            .foregroundColor(Color(hex: "#71717A"))
                            .multilineTextAlignment(.center)
                            .padding(.bottom, 8)
                    }
                    .frame(height: 91)
                    .frame(maxWidth: .infinity)
                    .background(isSelected ? Color(hex: "#EBEDF4") : .white)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(hex: "#D1D5DB"), lineWidth: 1)
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
}
