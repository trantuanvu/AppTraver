//
//  FlagView.swift
//  Eluxia
//
//  Created by admin on 9/11/25.
//

import SwiftUI


 func isEmojiFlag(_ s: String) -> Bool {
    let scalars = s.unicodeScalars
    guard !scalars.isEmpty else { return false }
    return scalars.allSatisfy { (0x1F1E6...0x1F1FF).contains(Int($0.value)) }
}


@ViewBuilder
 func FlagView(_ flag: String?) -> some View {
    if let f = flag, !f.isEmpty {
        if isEmojiFlag(f) {
            Text(f).font(.system(size: 16))
        } else {
            Image(f).resizable().frame(width: 16, height: 16)
                .clipShape(RoundedRectangle(cornerRadius: 2))
        }
    } else {
        Image(systemName: "flag.fill").imageScale(.small)
            .frame(width: 16, height: 16)
    }
}
