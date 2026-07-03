
import SwiftUI

struct PassengerInformationSheetView: View {

    @Binding var isPresented: Bool
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    @EnvironmentObject var userSession: UserSession
    let slot: PassengerSlot

    @StateObject private var kb = KeyboardObserver()

    @FocusState private var focused: FocusField?
    private enum FocusField: Hashable {
        case first, last, idCard, passno
    }

    @State private var hasInteractedWithFirstName = false
    @State private var isSelectingFromDropdown = false

    private enum UI {
        static let hPad: CGFloat = 20
        static let headerHeight: CGFloat = 56
        static let infoBoxHeight: CGFloat = 80
        static let buttonHeight: CGFloat = 50
        static let radius: CGFloat = 12
    }

    var body: some View {
        GeometryReader { _ in
            VStack(spacing: 16) {

                // MARK: HEADER
                header

                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {

                        VStack(spacing: 16) {
                            // Title
                            DropdownField(
                                title: "Title",
                                value: passengerVM.passengerModel.title,
                                error: passengerVM.passengerTitleError
                            ) {
                                focused = nil
                                dismissKeyboard()
                                passengerVM.activeSheet = .titlePicker
                                passengerVM.sheetContext = .passenger
                                passengerVM.editingSlot = slot
                                passengerVM.titleReturnSheet = .passengerInfo
                            }
                            .id("title")

                            // MARK: FIRST NAME
                            VStack(spacing: 6) {

                                LabeledTextField(
                                    title: "First name",
                                    placeholder: "(Ex: JAMES)",
                                    text: $passengerVM.passengerModel.firstName,
                                    error: passengerVM.passengerFirstNameError,
                                    isRequired:true,
                                    submitLabel: .next,
                                    autocap: .characters,
                                    disableAutocorrection: true,
                                    focusTag: .first,
                                    focusBinding: $focused
                                )
                                .id("first")

                                if shouldShowDropdown {

                                    PassengerHistoryDropdown(
                                        items: passengerVM.passengerHistory
                                    ) { item in
                                        isSelectingFromDropdown = true
                                        passengerVM.applyPassengerHistory(item)

                                        passengerVM.showPassengerHistory = false
                                        focused = .first
                                    }
                                }
                            }
                            .zIndex(999)

                            // LAST NAME
                            LabeledTextField(
                                title: "Last name",
                                placeholder: "(Ex: DOE)",
                                text: $passengerVM.passengerModel.lastName,
                                error: passengerVM.passengerLastNameError,
                                isRequired:true,
                                submitLabel: .next,
                                autocap: .characters,
                                disableAutocorrection: true,
                                focusTag: .last,
                                focusBinding: $focused
                            )
                            .id("last")

                            // DOB
                            ButtonField(
                                title: "Date of birth",
                                icon: passengerVM.dob.isEmpty ? "calendarInfo" : "calendarInfo_active",
                                placeholder: "dd/mm/yyyy",
                                displayText: passengerVM.dob,
                                isActive: !passengerVM.dob.isEmpty,
                                onTap: {
                                    focused = nil
                                    dismissKeyboard()
                                    print("🧨 TAP DOB")
                                    print("slot =", slot)
                                    passengerVM.editingSlot = slot   // ✅ MẤU CHỐT
                                    passengerVM.activeSheet = .dobPicker
                                },
                                error: passengerVM.dobError
                            )
                            .id("dob")

                            // Nationality
                            DropdownField(
                                title: "Nationality",
                                value: passengerVM.nationality,
                                error: passengerVM.nationalityError
                            ) {
                                focused = nil
                                dismissKeyboard()
                                passengerVM.activeSheet = .nationalityPicker
                            }
                            .id("nat")

                            if passengerVM.requiresPassport == false {
                                LabeledTextField(
                                    title: "ID card/Passport no.",
                                    placeholder: "(Enter your ID or Passport number)",
                                    text: $passengerVM.idOrPassport,
                                    error: passengerVM.idOrPassportError,
                                    isRequired: passengerVM.revalidatePassportMandatory, // ✅ KEY FIX
                                    keyboardType: .numberPad,
                                    submitLabel: .done,
                                    autocap: .never,
                                    disableAutocorrection: true,
                                    focusTag: .idCard,
                                    focusBinding: $focused
                                )
                                .id("idCard")
                                .onSubmit {
                                    focused = nil
                                    dismissKeyboard()
                                }
                            }

                            // Passport flow
                            if passengerVM.requiresPassport {

                                LabeledTextField(
                                    title: "Passport no.",
                                    placeholder: "(Enter passport number)",
                                    text: $passengerVM.passportNumber,
                                    error: passengerVM.passportNumberError,
                                    isRequired:true,
                                    keyboardType: .namePhonePad,
                                    submitLabel: .done,
                                    autocap: .characters,
                                    disableAutocorrection: true,
                                    focusTag: .passno,
                                    focusBinding: $focused
                                )
                                .id("passno")

                                DropdownField(
                                    title: "Country of issue",
                                    value: passengerVM.countryOfIssue,
                                    error: passengerVM.countryOfIssueError
                                ) {
                                    focused = nil
                                    dismissKeyboard()
                                    passengerVM.activeSheet = .countryOfIssuePicker
                                }
                                .id("issue")

                                ButtonField(
                                    title: "Expiry date",
                                    icon: passengerVM.expiryDate.isEmpty ? "calendarInfo" : "calendarInfo_active",
                                    placeholder: "dd/mm/yyyy",
                                    displayText: passengerVM.expiryDate,
                                    isActive: !passengerVM.expiryDate.isEmpty,
                                    onTap: {
                                        focused = nil
                                        dismissKeyboard()
                                        passengerVM.activeSheet = .expiryPicker
                                    },
                                    error: passengerVM.expiryDateError
                                )
                                .id("expiry")
                            }

                            Color.clear.frame(height: 4)
                        }
                        .padding(.horizontal, UI.hPad)
                        .padding(.top, 8)
                        .padding(.bottom, kb.height + 80)
                        .background(
                            Color(hex: "#ECF4FB")
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    focused = nil
                                    dismissKeyboard()
                                    passengerVM.showPassengerHistory = false
                                }
                        )
                    }
                    .scrollDismissesKeyboard(.interactively)

                    // ✅ AUTO SCROLL (TRAVELOKA STYLE)
                    .onChange(of: focused) { field in
                        guard let field else { return }

                        DispatchQueue.main.async {
                            withAnimation(.easeOut(duration: 0.25)) {
                                proxy.scrollTo(idFor(field), anchor: .top)
                            }
                        }

                        if field == .first {
                            handleFirstFocus()
                        } else {
                            passengerVM.showPassengerHistory = false
                        }
                    }
                    
                    // ✅ KEYBOARD CHANGE
                    .onChange(of: kb.height) { _ in
                        guard let field = focused else { return }

                        DispatchQueue.main.async {
                            withAnimation(.easeOut(duration: 0.25)) {
                                proxy.scrollTo(idFor(field), anchor: .top)
                            }
                        }
                    }
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            bottomButton
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)

        // MARK: FIRST NAME TEXT CHANGE
        .onChange(of: passengerVM.passengerModel.firstName) { value in
            guard hasInteractedWithFirstName else { return }

            if value.isEmpty {
                if !isSelectingFromDropdown &&
                   !passengerVM.passengerHistory.isEmpty {
                    passengerVM.showPassengerHistory = true
                }
            } else {
                passengerVM.showPassengerHistory = false
                isSelectingFromDropdown = false
            }
        }

        .onAppear {
            guard userSession.isLoggedIn else { return }

            Task {
                await passengerVM.fetchPassengerHistory()
            }
        }
    }
}

//
// MARK: - LOGIC
//
private extension PassengerInformationSheetView {

    var shouldShowDropdown: Bool {
        userSession.isLoggedIn &&
        passengerVM.showPassengerHistory &&
        hasInteractedWithFirstName &&
        passengerVM.passengerModel.firstName.isEmpty &&
        !passengerVM.passengerHistory.isEmpty
    }

    func handleFirstFocus() {
        guard userSession.isLoggedIn else { return }

        hasInteractedWithFirstName = true

        if passengerVM.passengerModel.firstName.isEmpty &&
           !passengerVM.passengerHistory.isEmpty {
            passengerVM.showPassengerHistory = true
        }
    }

  private  func idFor(_ field: FocusField) -> String {
        switch field {
        case .first: return "first"
        case .last: return "last"
        case .idCard: return "idCard"
        case .passno: return "passno"
        }
    }

    func dismissKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
    }
}

//
// MARK: - UI
//
private extension PassengerInformationSheetView {

    var header: some View {
        HStack {
            Button {
                dismissKeyboard()
                withAnimation { isPresented = false }
            } label: {
                Image("cancel_x")
                    .resizable()
                    .frame(width: 16, height: 16)
            }

            Spacer()

            Text("Passenger information")
                .font(.system(size: 20, weight: .semibold))

            Spacer()
        }
        .padding(.horizontal, UI.hPad)
        .frame(height: UI.headerHeight)
    }

    var bottomButton: some View {
        VStack {
            Button {
                focused = nil
                dismissKeyboard()

                if passengerVM.validatePassengerFields(),
                   passengerVM.saveCurrentForm(to: slot) {
                    withAnimation {
                        isPresented = false
                    }
                }

            } label: {
                Text("Done")
                    .foregroundColor(.white)
                    .frame(height: UI.buttonHeight)
                    .frame(maxWidth: .infinity)
                    .background(Color(hex: "#3A6BB2"))
                    .cornerRadius(UI.radius)
            }
            .padding(.horizontal, UI.hPad)
            .padding(.bottom, 12)
        }
        .background(.ultraThinMaterial)
    }
}
