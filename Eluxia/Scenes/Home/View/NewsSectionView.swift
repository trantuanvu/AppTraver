//
//  NewsSectionView.swift
//  Eluxia
//
//  Created by admin on 29/8/25.
//

import SwiftUI

struct NewsSectionView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("News")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.black)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(0..<5, id: \.self) { index in
                        VStack(alignment: .leading, spacing: 6) {
                            Image("newImage") // demo image
                                .resizable()
                                .frame(width: 228, height: 120)
                                .cornerRadius(6)
                            
                            Text("Title \(index + 1)")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.black)
                            
                            Text("Subtitle for news item")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                        }
                        .frame(width: 228)
                    }
                }
            }
        }
    }
}
