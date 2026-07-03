



import SwiftUI

struct DoubleSliderView: View {
    @Binding var minValue: Double
    @Binding var maxValue: Double

    let range: ClosedRange<Double>
    let step: Double
    let minLabel: String
    let maxLabel: String
    let activeColor: Color

    private let thumbSize: CGFloat = 20

    var body: some View {
        VStack(spacing: 6) {

            // MARK: LABELS (FIX spacing + color perception)
            HStack {
                Text(minLabel)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#0E2633"))

                Spacer()

                Text(maxLabel)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#0E2633"))
            }
            .padding(.horizontal, 4)

            GeometryReader { geo in
                let width = geo.size.width
                let total = range.upperBound - range.lowerBound

                let minPos = CGFloat((minValue - range.lowerBound) / total) * width
                let maxPos = CGFloat((maxValue - range.lowerBound) / total) * width

                ZStack(alignment: .leading) {

                    // TRACK
                    Capsule()
                        .fill(Color(hex: "#D1D5DB"))
                        .frame(height: 6)

                    // ACTIVE
                    Capsule()
                        .fill(activeColor)
                        .frame(width: maxPos - minPos, height: 6)
                        .offset(x: minPos)

                    // MIN THUMB
                    Circle()
                        .fill(Color.white)
                        .frame(width: thumbSize, height: thumbSize)
                        .overlay(Circle().stroke(activeColor, lineWidth: 2))
                        .shadow(color: .black.opacity(0.08), radius: 2)
                        .offset(x: minPos - thumbSize / 2)
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    let x = min(max(0, value.location.x), maxPos)
                                    let ratio = x / width
//(raw / step).rounded() * step
                                    let raw = range.lowerBound + Double(ratio) * total
                                    let stepped = (raw / step).rounded(.toNearestOrAwayFromZero) * step

                                    minValue = min(max(stepped, range.lowerBound), maxValue)
                                }
                        )

                    // MAX THUMB
                    Circle()
                        .fill(Color.white)
                        .frame(width: thumbSize, height: thumbSize)
                        .overlay(Circle().stroke(activeColor, lineWidth: 2))
                        .shadow(color: .black.opacity(0.08), radius: 2)
                        .offset(x: maxPos - thumbSize / 2)
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    let x = max(min(width, value.location.x), minPos)
                                    let ratio = x / width

                                    let raw = range.lowerBound + Double(ratio) * total
                                    let stepped = (raw / step).rounded() * step

                                    maxValue = max(min(stepped, range.upperBound), minValue)
                                }
                        )
                }
            }

            
            .frame(height: thumbSize)
        }
        .frame(height: 52)
    }
}





  
