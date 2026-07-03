

import SwiftUI

struct LabeledTextField<F: Hashable>: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var error: String? = nil
    var isRequired: Bool = false
    var keyboardType: UIKeyboardType = .default
    var submitLabel: SubmitLabel = .done
    var onSubmit: (() -> Void)? = nil
    var autocap: TextInputAutocapitalization = .words
    var disableAutocorrection: Bool = true

    // NEW: focus option
    var focusTag: F? = nil
    var focusBinding: FocusState<F?>.Binding? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                Text(title).font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(hex: "#0F1330"))
                if isRequired { Text("*").foregroundColor(Color(hex: "#EF4444")) }
            }

            TextField(placeholder, text: $text)
                .textFieldStyle(.plain)
                .font(.system(size: 14))
                .padding(.horizontal, 12)
                .frame(height: 50)
                .background(Color.white)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(error != nil ? Color(hex: "#EF4444")
                                             : Color(hex: "#D1D5DB"), lineWidth: 1)
                )
                .foregroundColor(Color(hex: "#0F1330"))
                .tint(Color(hex: "#345091"))
                .keyboardType(keyboardType)
                .textInputAutocapitalization(autocap)
                .autocorrectionDisabled(disableAutocorrection)
                .submitLabel(submitLabel)
                .onSubmit { onSubmit?() }
                .applyFocusIfProvided(focusBinding, focusTag) // ✅

            if let error {
                Text(error).font(.system(size: 12))
                    .foregroundColor(Color(hex: "#EF4444"))
            }
        }
    }
}

private extension View {
    func applyFocusIfProvided<F: Hashable>(
        _ binding: FocusState<F?>.Binding?, _ tag: F?
    ) -> some View {
        guard let binding, let tag else { return AnyView(self) }
        return AnyView(self.focused(binding, equals: tag))
    }
}
