

import SwiftUI

struct MyBookingsEmptyView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image("couldn't_find")
                .resizable()
                .scaledToFit()
                .frame(width: 366, height: 246)

        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(.top, 16)    // giống hình: cách "Your flight booking" 1 đoạn nhỏ
        .padding(.bottom, 32)
    }
}

