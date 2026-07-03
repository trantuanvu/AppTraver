//
//  CheckboxRowView.swift
//  Eluxia
//
//  Created by admin on 16/9/25.
//

import SwiftUI

struct CheckboxRowView: View {
    let label: String
    let rightLabel: String?
    var isChecked: Bool
    var onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(Color(hex: "#345091"), lineWidth: 1)
                        .frame(width: 20, height: 20)
                    
                    if isChecked {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(hex: "#345091"))
                            .frame(width: 20, height: 20)
                        
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white) // checkmark nổi bật trên nền xanh
                    }
                }
                
                Text(label)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#0F1330"))
                
                Spacer()
                
                if let r = rightLabel {
                    Text(r)
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#0F1330"))
                }
            }
            .contentShape(Rectangle())
            .padding(.vertical, 6)
        }
        .buttonStyle(PlainButtonStyle())
    }
}
