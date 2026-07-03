////
////  OrDivider.swift
////  Eluxia
////
////  Created by admin on 10/8/25.
////
//
//import SwiftUI
//
//struct OrDivider: View {
//    var body: some View {
//        HStack {
//            // Line bên trái
//            Rectangle()
//                .fill(Color(hex: "#D4D4D8"))
//                .frame(height: 1.5)
//            
//            // Chữ OR
//            Text("Or continue with")
//                .foregroundColor(Color(hex: "#A1A1AA"))
//                //.font(.largeTitle)
//                .fontWeight(.semibold)
//                .font(.system(size: 14))
//               // .padding(.horizontal, 2)
//            
//            // Line bên phải
//            Rectangle()
//                .fill(Color(hex: "#D4D4D8"))
//                .frame(height: 1.5)
//        }
//        .padding(.top, 25)
//    
//        .padding(.horizontal,16)
//        .padding(.leading,16)
//        .padding(.trailing,16)
//    }
//}
//
//#Preview {
//    OrDivider()
//}




//
//  OrDivider.swift
//  Eluxia
//

import SwiftUI

struct OrDivider: View {
    var body: some View {
        HStack(spacing: 12) {

            Rectangle()
                .fill(Color(hex: "#D4D4D8"))
                .frame(height: 1)
               // .frame(maxWidth: .infinity)

            Text("Or continue with")
                .foregroundColor(Color(hex: "#A1A1AA"))
                .fontWeight(.semibold)
                .font(.system(size: 14))
                .fixedSize()

            Rectangle()
                .fill(Color(hex: "#D4D4D8"))
                .frame(height: 1)
               // .frame(maxWidth: .infinity)
        }
      //  .frame(maxWidth: .infinity)
       
        
    }
}
