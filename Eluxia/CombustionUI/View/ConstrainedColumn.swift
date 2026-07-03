//
//  ConstrainedColumn.swift
//  Eluxia
//
//  Created by admin on 28/10/25.
//

import Foundation

import SwiftUI

struct ConstrainedColumn: ViewModifier {
    var maxColumn: CGFloat = 360        // 340–380 tuỳ bạn
    var gutter: CGFloat = 16            // padding 2 bên

    func body(content: Content) -> some View {
        GeometryReader { geo in
            let safeWidth = geo.size.width
            // Cột = min(maxColumn, màn hình - 2*gutter)
            let column = min(maxColumn, max(0, safeWidth - gutter * 2))
            HStack(spacing: 0) {
                Spacer(minLength: 0)
                content
                    .frame(width: column) // ✅ KHÔNG vượt màn
                Spacer(minLength: 0)
            }
            .padding(.horizontal, gutter)
        }
    }
}

extension View {
    func constrainedColumn(maxColumn: CGFloat = 360, gutter: CGFloat = 16) -> some View {
        self.modifier(ConstrainedColumn(maxColumn: maxColumn, gutter: gutter))
    }
}
