

import SwiftUI

struct ContactInformationView: View {

    @Binding var isPresented: Bool
    @EnvironmentObject var passengerVM: PassengerInfoViewModel
    @EnvironmentObject var homeVM: HomeViewModel
    @EnvironmentObject var userSession: UserSession

    @StateObject private var kb = KeyboardObserver()

    @FocusState private var focused: FocusField?
    private enum FocusField: Hashable { case first, last, phone, email,areaCode, postalCode }

    @State private var hasInteractedWithFirstName = false
    @State private var isSelectingFromDropdown = false

    private let actionAreaHeight: CGFloat = 20

    var body: some View {
        VStack(spacing: 0) {

            header

            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {

                    VStack(spacing: 16) {

                        DropdownField(
                            title: "Title",
                            value: passengerVM.model.title,
                            error: passengerVM.contactTitleError
                        ) {
                            focused = nil
                            dismissKeyboard()
                            passengerVM.titleReturnSheet = .contactInfo 
                            passengerVM.activeSheet = .titlePicker
                        }
                        .id("title")

                        // FIRST NAME
                        VStack(spacing: 6) {

                            LabeledTextField(
                                title: "First name",
                                placeholder: "(Ex: JAMES)",
                                text: $passengerVM.model.firstName,
                                error: passengerVM.contactFirstNameError,
                                isRequired:true,
                                submitLabel: .next,
                                autocap: .characters,
                                disableAutocorrection: true,
                                focusTag: .first,
                                focusBinding: $focused
                            )
                            .id("first")

                            if shouldShowDropdown {
                                ContactHistoryDropdown(
                                    items: passengerVM.contactHistory
                                ) { item in
                                    isSelectingFromDropdown = true
                                    passengerVM.applyContactHistory(item)

                                    passengerVM.showContactHistory = false
                                    focused = .first
                                }
                            }
                        }
                        .zIndex(999)

                        // LAST
                        LabeledTextField(
                            title: "Last name",
                            placeholder: "(Ex: DOE)",
                            text: $passengerVM.model.lastName,
                            error: passengerVM.contactLastNameError,
                            isRequired:true,
                            submitLabel: .next,
                            autocap: .characters,
                            disableAutocorrection: true,
                            focusTag: .last,
                            focusBinding: $focused
                        )
                        .id("last")

                        // PHONE
                        PhoneNumberField(
                            code: passengerVM.selectedAreaCode?.code ?? "+84",
                            flag: passengerVM.selectedAreaCode?.flag ?? "flag",
                            number: $passengerVM.model.phoneNumber,
                            error: passengerVM.contactPhoneError,
                            onTapCode: {
                                focused = nil
                                dismissKeyboard()
                                passengerVM.activeSheet = .areaCodePicker
                            },
                            onBeginEditing: {},
                            focusTag: .phone,
                            focusBinding: $focused
                        )
                        .id("phone")

                        // EMAIL
                        LabeledTextField(
                            title: "Email",
                            placeholder: "(Ex: jamesdoe@gmail.com)",
                            text: $passengerVM.model.email,
                            error: passengerVM.contactEmailError,
                            isRequired:true,
                            keyboardType: .emailAddress,
                            submitLabel: .done,
                            autocap: .never,
                            disableAutocorrection: true,
                            focusTag: .email,
                            focusBinding: $focused
                        )
                        .id("email")
                        
                        // check thêm
                        

                        if passengerVM.isAreaCodeRequired {
                            LabeledTextField(
                                title: "Area code",
                                placeholder: "(Ex: +84)",
                                text: $passengerVM.model.areaCode,
                                error: passengerVM.contactAreaCodeError,
                                isRequired:true,
                                keyboardType: .phonePad,
                                submitLabel: .next,
                                autocap: .never,
                                disableAutocorrection: true,
                                focusTag: .areaCode,
                                focusBinding: $focused
                            )
                            .id("areaCode")
                        }
                        
                        // POSTAL CODE
                        if passengerVM.isPostalCodeRequired {
                            LabeledTextField(
                                title: "Postal code",
                                placeholder: "(Ex: 53001)",
                                text: $passengerVM.model.postalCode,
                                error: passengerVM.contactPostalCodeError,
                                isRequired:true,
                                submitLabel: .done,
                                autocap: .never,
                                disableAutocorrection: true,
                                focusTag: .postalCode,
                                focusBinding: $focused
                            )
                            .id("postalCode")
                        }
                      
                        CheckboxView(
                            isChecked: $passengerVM.model.useForPassenger,
                            title: "Use this information for passenger information"
                        )

                        Color.clear.frame(height: 8)
                    }
                    .padding(.horizontal, 20)

                    // keyboard padding chuẩn
                    //.padding(.bottom, max(0, kb.height - 20) + actionAreaHeight)
                    .padding(.bottom, kb.height + actionAreaHeight)
                    .animation(.easeOut(duration: 0.2), value: kb.height)
                }
                .scrollDismissesKeyboard(.interactively)
                
                .contentShape(Rectangle())
                .onTapGesture {
                    focused = nil
                    dismissKeyboard()
                }

                
                .background(
                    Color.clear.contentShape(Rectangle())
                        .onTapGesture {
                            focused = nil
                            dismissKeyboard()
                        }
                )

                // ✅ FIX AUTO SCROLL (TRAVELLOKA STYLE)
                .onChange(of: focused) { field in
                    guard let field else { return }

                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                        withAnimation(.easeOut(duration: 0.25)) {
                            proxy.scrollTo(id(field), anchor: .top)
                        }
                    }

                    if field == .first {
                        handleFirstFocus()
                    } else {
                        passengerVM.showContactHistory = false
                    }
                }

                // ✅ FIX KEYBOARD CHANGE (double safety)
                .onChange(of: kb.height) { height in
                    guard let field = focused, height > 0 else { return }

                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                        withAnimation(.easeOut(duration: 0.25)) {
                            proxy.scrollTo(id(field), anchor: .top)
                        }
                    }
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            bottomButton
                .allowsHitTesting(true)
                
           
        }
       // .ignoresSafeArea(.keyboard, edges: .bottom)
        
        // first name logic
        .onChange(of: passengerVM.model.firstName) { value in
            guard hasInteractedWithFirstName else { return }

            if value.isEmpty {
                if !isSelectingFromDropdown &&
                   !passengerVM.contactHistory.isEmpty {
                    passengerVM.showContactHistory = true
                }
            } else {
                passengerVM.showContactHistory = false
                isSelectingFromDropdown = false
            }
        }

        
    }
}

//
// MARK: - LOGIC
//
private extension ContactInformationView {

    var shouldShowDropdown: Bool {
        passengerVM.showContactHistory &&
        hasInteractedWithFirstName &&
        passengerVM.model.firstName.isEmpty &&
        !passengerVM.contactHistory.isEmpty
    }

    func handleFirstFocus() {
        guard userSession.isLoggedIn else { return }

        hasInteractedWithFirstName = true

        if passengerVM.model.firstName.isEmpty &&
           !passengerVM.contactHistory.isEmpty {
            passengerVM.showContactHistory = true
        }
    }

    private func id(_ field: FocusField) -> String {
        switch field {
        case .first: return "first"
        case .last: return "last"
        case .phone: return "phone"
        case .email: return "email"
        case .areaCode: return "areaCode"
        case .postalCode: return "postalCode"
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
private extension ContactInformationView {

    var header: some View {
        HStack {
            Spacer()
            Text("Contact information")
                .font(.system(size: 20, weight: .semibold))
            Spacer()
        }
        .padding(.vertical, 12)
    }

    var bottomButton: some View {
        VStack {

            Button {
                focused = nil
                dismissKeyboard()

                if passengerVM.validateContactFields() {
                    passengerVM.isContactSaved = true

                    if passengerVM.model.useForPassenger {

                        if let slot = passengerVM.applyContactAndReturnSlotIfNeeded(homeVM: homeVM) {

                            passengerVM.editingSlot = slot

                            // reload data
                            passengerVM.loadForm(from: passengerVM.entry(for: slot))

                            // close current sheet
                          
                            withAnimation {
                                passengerVM.activeSheet = .none
                            }

                            // reopen passenger sheet
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                               
                                withAnimation {
                                    passengerVM.activeSheet = .passengerInfo
                                }
                            }

                        } else {
                            withAnimation {
                                passengerVM.activeSheet = .none
                            }
                        }

                    } else {
                        withAnimation {
                            passengerVM.activeSheet = .none
                        }
                    }
                }

            } label: {
                Text("Done")
                    .foregroundColor(.white)
                    .frame(height: 50)
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(12)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 10)
        }
        .background(.ultraThinMaterial)
    }
}

