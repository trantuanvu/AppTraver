

import SwiftUI

struct TermsView: View {

    @State private var safariItem: SafariItem?

    var body: some View {
        VStack(spacing: 4) {

            // MARK: - First line
            HStack(spacing: 4) {
                Text("By signing in, I agree to K-Fly's")
                    .foregroundColor(Color(hex: "#71717A"))

                Text("Terms of Use")
                    .foregroundColor(Color(hex: "#0F1330"))
                    .underline()
                    .onTapGesture {
                       // openSafari("https://stg.eluxia.org/en/terms-of-use?currency=USD")
                        openSafari("https://kfly9.com/en/terms-of-use?currency=USD")
                    }

                Text("and")
                    .foregroundColor(Color(hex: "#A1A1AA"))
            }
            .font(.system(size: 14))
            .multilineTextAlignment(.center)

            // MARK: - Second line
            Text("Privacy Policies")
                .font(.system(size: 14))
                .foregroundColor(Color(hex: "#0F1330"))
                .underline()
                .multilineTextAlignment(.center)
                .onTapGesture {
                   // openSafari("https://stg.eluxia.org/en/privacy-policy?currency=USD")
                    openSafari("https://kfly9.com/en/privacy-policy?currency=USD")
                }
        }
        .frame(maxWidth: .infinity)
        .multilineTextAlignment(.center)
        .sheet(item: $safariItem) { item in
            SafariOpenView(url: item.url)
        }
    }

    private func openSafari(_ link: String) {
        guard let url = URL(string: link) else { return }
        safariItem = SafariItem(url: url)
    }
}
