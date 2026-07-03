//
//



import SwiftUI

struct SelectedUpPriceCarousel: View {

    let items: [SelectedCard]
    let context: FlightCardContext
    var maxCardWidth: CGFloat = 340
    var spacing: CGFloat = 12
    var onViewDetails: (SelectedCard) -> Void
    var showLegChip: Bool = true

    private let cardHeight: CGFloat = 176

    var body: some View {

        if items.count == 1, let first = items.first {

            TicketCardFromUpPrice(
                card: first.card,
                context: context,
                leg: first.leg,
                onViewDetails: { onViewDetails(first) },
                onTap: { onViewDetails(first) },
                showLegChip: showLegChip
            )
            .frame(width: maxCardWidth, height: cardHeight)
            .shadow(color: .black.opacity(0.12), radius: 12, x: 0, y: 6)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)

        } else {

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: spacing) {
                    ForEach(items) { it in
                        TicketCardFromUpPrice(
                            card: it.card,
                            context: context,
                            leg: it.leg,
                            onViewDetails: { onViewDetails(it) },
                            onTap: { onViewDetails(it) },
                            showLegChip: showLegChip
                        )
                        .frame(width: maxCardWidth, height: cardHeight)
                        .shadow(color: .black.opacity(0.12), radius: 12, x: 0, y: 6)
                    }
                }
               .padding(.leading, 8)   // 🔥 đẩy card 1
                .padding(.trailing, 70)  // 🔥 chừa chỗ ló card 2
            }
            .frame(height: cardHeight + 16)
            .scrollClipDisabled() // 🔥 iOS 17+ bắt buộc
        }
    }
}
