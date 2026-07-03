//
//  AppHeaderView.swift
//  Eluxia
//
//  Created by admin on 16/4/26.
//

import SwiftUI

struct AppHeaderView: View {
    
    // MARK: - Config
    var title: String
    var height: CGFloat
    
    var onBack: (() -> Void)? = nil
    var onLangTap: () -> Void = {}
    
    // MARK: - UI Const
    private let horizontalInset: CGFloat = 16
    
    var body: some View {
        GeometryReader { geo in
            let safeTop = geo.safeAreaInsets.top
            
            ZStack(alignment: .top) {
                
                // MARK: - Background Gradient
                LinearGradient(
                    colors: [
                        Color(hex: "#374B90"),
                        Color(hex: "#3A6BB2"),
                        Color(hex: "#44BFFF")
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .ignoresSafeArea(edges: .top)
                
                VStack(spacing: 12) {
                    
                    // MARK: - TOP ROW (Logo + Lang)
                    HStack {
                        Image("logo_eluxia")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 110)
                        
                        Spacer()
                        
                        Button(action: onLangTap) {
                            HStack(spacing: 6) {
                                Image("globle")
                                    .resizable()
                                    .frame(width: 20, height: 20)
                                
                                Text("EN | USD")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(Color(hex: "#0F1330"))
                                
                                Image("chevron_down")
                                    .resizable()
                                    .frame(width: 12, height: 12)
                            }
                            .padding(.horizontal, 8)
                            .frame(height: 40)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.white.opacity(0.25))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.white.opacity(0.6), lineWidth: 1)
                            )
                        }
                    }
                    
                    // MARK: - NAV ROW (Back + Title)
                    ZStack {
                        
                        // Title center
                        Text(title)
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(Color(hex: "#ECF9FF"))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        
                        // Back button left
                        HStack {
                            if let onBack {
                                Button(action: onBack) {
                                    Image("back")
                                        .resizable()
                                        .frame(width: 24, height: 24)
                                        .padding(10)

                                }
                            }
                            
                            Spacer()
                        }
                    }
                }
                .padding(.horizontal, horizontalInset)
                .padding(.top, safeTop + 44)
            }
        }
        .frame(height: height)
    }
}
