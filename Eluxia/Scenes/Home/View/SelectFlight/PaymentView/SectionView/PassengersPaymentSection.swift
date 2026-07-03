

import SwiftUI

struct PassengersPaymentSection: View {
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    @State private var expandedIds: Set<String> = []
    private let corner: CGFloat = 16

    var body: some View {
        VStack(spacing: 12) {
            if passengerVM.summaryPassengers.isEmpty {
                emptyCard
            } else {
                ForEach(groupedAndIndexed(), id: \.p.id) { item in
                    passengerCard(
                        indexInType: item.indexInType,
                        typeDisplay: item.typeDisplay,
                        p: item.p
                    )
                }
            }
        }
    }

    private func groupedAndIndexed() -> [(indexInType: Int, typeDisplay: String, p: BookingSummaryData.Passenger)] {
        let arr = passengerVM.summaryPassengers
        var counters: [String: Int] = [:]
        var out: [(Int, String, BookingSummaryData.Passenger)] = []

        for p in arr {
            let t = p.type.uppercased()
            counters[t, default: 0] += 1
            let idx = counters[t]
            let typeDisplay: String
            switch t {
            case PassengerCode.ADT.rawValue: typeDisplay = PassengerCode.ADT.displayName
            case PassengerCode.CHD.rawValue: typeDisplay = PassengerCode.CHD.displayName
            case PassengerCode.INF.rawValue: typeDisplay = PassengerCode.INF.displayName
            default: typeDisplay = "-"
            }
            out.append((idx, typeDisplay, p) as! (Int, String, BookingSummaryData.Passenger))
        }
        return out
    }

    private func passengerCard(indexInType: Int, typeDisplay: String, p: BookingSummaryData.Passenger) -> some View {
        let isExpanded = Binding<Bool>(
            get: { expandedIds.contains(p.id) },
            set: { newVal in
                if newVal { _ = expandedIds.insert(p.id) }
                else { _ = expandedIds.remove(p.id) }
            }
        )

        return VStack(spacing: 0) {
            headerRow(indexInType: indexInType, typeDisplay: typeDisplay, p: p, isExpanded: isExpanded)
                .frame(height: 48)
                .contentShape(Rectangle())
                .onTapGesture { withAnimation(.easeInOut(duration: 0.2)) { isExpanded.wrappedValue.toggle() } }

            if isExpanded.wrappedValue {
                contentRows(p: p)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(Color.white)
        .cornerRadius(corner)
        .overlay(RoundedRectangle(cornerRadius: corner).stroke(Color(hex: "#E5E7EB"), lineWidth: 1))
        .shadow(color: Color.black.opacity(0.10), radius: 12, x: 0, y: 6)
    }

    private func headerRow(indexInType: Int, typeDisplay: String, p: BookingSummaryData.Passenger, isExpanded: Binding<Bool>) -> some View {
        HStack(spacing: 10) {
            Image("user_Pi")
                .resizable()
                .frame(width: 20, height: 20)

            Text("\(typeDisplay) \(indexInType): \(displayNameUppercased(p))")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color(hex: "#3F95DB"))
                .lineLimit(nil)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            Spacer()

            Image(isExpanded.wrappedValue ? "chevron_down_p" : "chevron_up_p")
                .resizable()
                .frame(width: 24, height: 24)
        }
        .padding(.horizontal, 16)
    }

    private func contentRows(p: BookingSummaryData.Passenger) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            lineDot(title: "Age type:", value: ageTypeText(p))
            lineDot(title: "Gender:", value: prettyGender(p.gender))
            lineDot(title: "Date of birth:", value: Self.formatISODateToDayMonYear(p.dateOfBirth))

            if passengerVM.requiresPassport {
                Text("Travel document details")
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: "#71717A"))
                    .padding(.horizontal, 16)
                    .padding(.top, 4)

                lineDot(title: "Passport number:", value: firstNonEmpty(p.idCardPassportNo, p.passportNo))
                lineDot(title: "Country of issued:", value: countryName(fromISO2: firstNonEmpty(p.passportIssueCountryCode, p.countryCode)))
                lineDot(title: "Date of expired:", value: Self.formatISODateYMD(p.passportExpiryDate))
            }
        }
        .padding(.vertical, 12)
        .padding(.bottom, 12)
    }

    private func lineDot(title: String, value: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Circle()
                .fill(Color.black)
                .frame(width: 6, height: 6)
                .padding(.top, 6)

            Text("\(title) \(value)")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(hex: "#1E293B"))
                .lineLimit(nil)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            Spacer()
        }
        .padding(.horizontal, 16)
    }

    private var emptyCard: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image("user_Pi").resizable().frame(width: 20, height: 20)
                Text("Passengers")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(hex: "#3F95DB"))
                Spacer()
            }
            .padding(.horizontal, 16)
            .frame(height: 48)

            Text("No passenger data")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(hex: "#0F1330"))
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
        }
        .background(Color.white)
        .cornerRadius(corner)
        .overlay(RoundedRectangle(cornerRadius: corner).stroke(Color(hex: "#E5E7EB"), lineWidth: 1))
        .shadow(color: Color.black.opacity(0.10), radius: 12, x: 0, y: 6)
    }

    private func displayNameUppercased(_ p: BookingSummaryData.Passenger) -> String {
        let f = p.firstName.trimmingCharacters(in: .whitespaces)
        let l = p.lastName.trimmingCharacters(in: .whitespaces)
        let joined = [f, l].filter { !$0.isEmpty }.joined(separator: " ")
        return joined.isEmpty ? "-" : joined.uppercased()
    }

    private func prettyGender(_ g: String?) -> String {
        switch (g ?? "").uppercased() {
        case "M": return "Male"
        case "F": return "Female"
        default: return "-"
        }
    }

    private func ageTypeText(_ p: BookingSummaryData.Passenger) -> String {
        switch p.type.uppercased() {
        case PassengerCode.ADT.rawValue: return PassengerCode.ADT.displayName
        case PassengerCode.CHD.rawValue: return PassengerCode.CHD.displayName
        case PassengerCode.INF.rawValue: return PassengerCode.INF.displayName
        default: return "-"
        }
    }

    private func countryName(fromISO2 code: String?) -> String {
        guard let c = code?.uppercased(), !c.isEmpty else { return "-" }

        if let hit = passengerVM.countryResults.first(where: { ($0.code ?? "").uppercased() == c }) {
            let name = (Mirror(reflecting: hit).children.first { $0.label == "name" }?.value as? String) ?? ""
            if !name.isEmpty { return name }
        }

        return Locale(identifier: "en_US").localizedString(forRegionCode: c) ?? c
    }

    private func firstNonEmpty(_ s1: String?, _ s2: String?) -> String {
        let a = (s1 ?? "").trimmingCharacters(in: .whitespaces)
        if !a.isEmpty { return a }
        let b = (s2 ?? "").trimmingCharacters(in: .whitespaces)
        return b.isEmpty ? "-" : b
    }

    private static let isoIn: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(secondsFromGMT: 0)
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    private static let dobOutDayMonYear: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(secondsFromGMT: 0)
        f.dateFormat = "dd MMM yyyy"
        return f
    }()

    private static let isoOutYMD: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(secondsFromGMT: 0)
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    private static func formatISODateToDayMonYear(_ iso: String?) -> String {
        guard let iso, let d = isoIn.date(from: iso) else { return "-" }
        return dobOutDayMonYear.string(from: d)
    }

    private static func formatISODateYMD(_ iso: String?) -> String {
        guard let iso, let d = isoIn.date(from: iso) else { return "-" }
        return isoOutYMD.string(from: d)
    }
}
