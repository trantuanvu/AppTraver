

import SwiftUI

struct LanguageCurrencyBottomSheetView: View {
       @Binding var isPresented: Bool
       @Binding var selectedLanguage: String
       @Binding var selectedCurrency: String
       @Binding var selectedLanguageCode: String
    
//    private let languages = [
//        ("globle", "EN", "Global (English)"),
//        ("vn", "VI", "Tiếng Việt"),
//        ("jp", "JP", "日本語"),
//        ("fr", "FR", "Français")
//    ]
//
//    
//    private let currencies = [
//        ("US Dollar", "USD"),
//        ("Vietnamese Dong", "VND"),
//        ("Japanese Yen", "JPY"),
//        ("Euro", "EUR")
//    ]
    
    
    private let languages = [
        ("globle", "EN", "Global (English)")
       
    ]

    
    private let currencies = [
        ("US Dollar", "USD")
       
    ]
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                
                // MARK: - Header
                HStack {
                    Spacer()
                    Text("Language")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(Color(hex: "#0F1330"))
                    Spacer()
                    Button(action: { isPresented = false }) {
                        Text("Cancel")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color(hex: "#345091"))
                    }
                }
                .padding(.top, 10)
                
                // MARK: - Language Card
                VStack(spacing: 0) {
                    ForEach(languages, id: \.2) { item in
                        HStack {
                            Image(item.0)
                                .resizable()
                                .frame(width: 24, height: 24)
                            Text(item.2)
                                .font(.system(size: 14, weight: .regular))
                                .foregroundColor(Color(hex: "#0F1330"))
                            Spacer()
                            if selectedLanguage == item.1 {
                                Image("check")
                                    .transition(.scale.combined(with: .opacity))
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(selectedLanguage == item.1 ? Color(hex: "#EBF0F7") : Color.white)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            withAnimation(.spring()) {
                                selectedLanguage = item.1      // EN, VI, JP, FR
                                selectedLanguageCode = item.0  // flag image
                            }
                        }
                        Divider()
                    }
                }
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 3)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(hex: "#E5E7EB")))
                
                // MARK: - Currency Title
                Text("Currency")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(Color(hex: "#0F1330"))
                
                // MARK: - Currency Card
                VStack(spacing: 0) {
                    ForEach(currencies, id: \.0) { item in
                        HStack {
                            if selectedCurrency == item.1 {
                                Image("check")
                                    .transition(.scale.combined(with: .opacity))
                            } else {
                                Spacer().frame(width: 24)
                            }
                            Text(item.0)
                                .font(.system(size: 14, weight: .regular))
                                .foregroundColor(Color(hex: "#0F1330"))
                            Spacer()
                            Text(item.1)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(Color(hex: "#0F1330"))
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(selectedCurrency == item.1 ? Color(hex: "#EBF0F7") : Color.white)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            withAnimation(.spring()) {
                                selectedCurrency = item.1
                            }
                        }
                        Divider()
                    }
                }
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 3)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(hex: "#E5E7EB")))
                
                // MARK: - Done Button
                Button(action: {
                    print("✅ Done with language: \(selectedLanguage), currency: \(selectedCurrency)")
                       isPresented = false
                }) {
                    Text("Done")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(Color(hex: "#3A6BB2"))
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)
                }
            }
            .padding(20)
        }
        .background(Color(hex: "#F2F3F8").ignoresSafeArea())
    }
}
