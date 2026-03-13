//
//  SignUpView.swift
//  FBLA
//
//  Created by Geonhee Shin on 3/11/26.
//

import SwiftUI

struct SignUpView: View {
    @EnvironmentObject var authManager: AuthManager
    @Environment(\.dismiss) var dismiss

    // Fields
    @State private var fullName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var chapter = ""
    @State private var grade = ""
    @State private var showPassword = false
    @State private var showConfirmPassword = false
    @State private var isLoading = false
    @State private var currentStep = 0   // 0 = personal, 1 = chapter, 2 = security
    @FocusState private var focusedField: Field?

    enum Field: Hashable { case name, email, chapter, grade, password, confirm }

    private let grades = ["9th Grade", "10th Grade", "11th Grade", "12th Grade", "College", "Alumni"]

    // MARK: - Validation

    private var nameValid: Bool { fullName.trimmingCharacters(in: .whitespaces).count >= 2 }
    private var emailValid: Bool { email.contains("@") && email.contains(".") }
    private var chapterValid: Bool { chapter.trimmingCharacters(in: .whitespaces).count >= 2 }
    private var passwordValid: Bool { password.count >= 6 }
    private var passwordsMatch: Bool { password == confirmPassword && !password.isEmpty }
    private var step0Valid: Bool { nameValid && emailValid }
    private var step1Valid: Bool { chapterValid && !grade.isEmpty }
    private var step2Valid: Bool { passwordValid && passwordsMatch }

    var body: some View {
        ZStack {
            FBLAColors.heroGradient.ignoresSafeArea()

            GeometryReader { geo in
                Circle()
                    .fill(FBLAColors.goldAccent.opacity(0.05))
                    .frame(width: 350)
                    .offset(x: -100, y: geo.size.height - 150)
            }
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Progress Indicator
                VStack(spacing: 12) {
                    Text(stepTitle)
                        .font(FBLAFonts.display(26))
                        .foregroundColor(.white)

                    Text(stepSubtitle)
                        .font(FBLAFonts.body(14))
                        .foregroundColor(.white.opacity(0.6))

                    // Step dots
                    HStack(spacing: 8) {
                        ForEach(0..<3) { i in
                            RoundedRectangle(cornerRadius: 3)
                                .fill(i == currentStep ? FBLAColors.goldAccent : Color.white.opacity(0.25))
                                .frame(width: i == currentStep ? 28 : 8, height: 6)
                                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: currentStep)
                        }
                    }
                    .padding(.top, 4)
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)
                .padding(.bottom, 28)

                // Form Card
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        switch currentStep {
                        case 0: personalInfoStep
                        case 1: chapterStep
                        case 2: securityStep
                        default: EmptyView()
                        }

                        // Error
                        if let error = authManager.errorMessage {
                            HStack(spacing: 8) {
                                Image(systemName: "exclamationmark.circle.fill")
                                Text(error).font(FBLAFonts.body(13))
                            }
                            .foregroundColor(FBLAColors.errorRed)
                            .padding(12)
                            .background(FBLAColors.errorRed.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }

                        // Navigation buttons
                        VStack(spacing: 12) {
                            Button { handleNext() } label: {
                                Group {
                                    if isLoading {
                                        HStack(spacing: 10) {
                                            ProgressView().tint(FBLAColors.navyBlue)
                                            Text("Creating Account...")
                                        }
                                    } else {
                                        Text(currentStep < 2 ? "Continue" : "Create Account")
                                    }
                                }
                                .fblaPrimaryButton(isEnabled: stepIsValid)
                            }
                            .disabled(!stepIsValid || isLoading)

                            if currentStep > 0 {
                                Button { withAnimation(.spring()) { currentStep -= 1 } } label: {
                                    Text("Back")
                                        .fblaSecondaryButton()
                                }
                            }
                        }
                    }
                    .padding(24)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .shadow(color: FBLAColors.navyBlue.opacity(0.2), radius: 24, x: 0, y: 8)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.white)
                        .fontWeight(.semibold)
                }
            }
        }
    }

    // MARK: Personal

    private var personalInfoStep: some View {
        VStack(spacing: 16) {
            LabeledInputField(label: "Full Name", icon: "person", placeholder: "Jane Smith") {
                TextField("Jane Smith", text: $fullName)
                    .focused($focusedField, equals: .name)
                    .textContentType(.name)
            }
            .validationState(nameValid || fullName.isEmpty ? .idle : .invalid("Name must be at least 2 characters"))

            LabeledInputField(label: "Email Address", icon: "envelope", placeholder: "you@school.edu") {
                TextField("you@school.edu", text: $email)
                    .focused($focusedField, equals: .email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
            .validationState(emailValid || email.isEmpty ? .idle : .invalid("Please enter a valid email"))
        }
    }

    // MARK: Chapter

    private var chapterStep: some View {
        VStack(spacing: 16) {
            LabeledInputField(label: "Chapter Name / School", icon: "building.2", placeholder: "Lincoln High School") {
                TextField("Lincoln High School", text: $chapter)
                    .focused($focusedField, equals: .chapter)
            }

            VStack(alignment: .leading, spacing: 6) {
                Label("Grade Level", systemImage: "graduationcap")
                    .font(FBLAFonts.bodyMedium(13))
                    .foregroundColor(FBLAColors.navyBlue.opacity(0.6))

                Picker("Grade", selection: $grade) {
                    Text("Select Grade").tag("")
                    ForEach(grades, id: \.self) { g in Text(g).tag(g) }
                }
                .pickerStyle(.menu)
                .tint(FBLAColors.navyBlue)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(FBLAColors.goldAccent.opacity(0.3), lineWidth: 1))
                .font(FBLAFonts.body(16))
            }
        }
    }

    // MARK: Security

    private var securityStep: some View {
        VStack(spacing: 16) {
            LabeledInputField(label: "Password", icon: "lock", placeholder: "••••••••") {
                ZStack(alignment: .trailing) {
                    Group {
                        if showPassword {
                            TextField("••••••••", text: $password)
                        } else {
                            SecureField("••••••••", text: $password)
                        }
                    }
                    .focused($focusedField, equals: .password)

                    Button { showPassword.toggle() } label: {
                        Image(systemName: showPassword ? "eye.slash" : "eye")
                            .foregroundColor(FBLAColors.navyBlue.opacity(0.4))
                            .padding(.trailing, 4)
                    }
                }
            }
            .validationState(passwordValid || password.isEmpty ? .idle : .invalid("Minimum 6 characters"))

            // Password strength indicator
            if !password.isEmpty {
                PasswordStrengthView(password: password)
            }

            LabeledInputField(label: "Confirm Password", icon: "lock.rotation", placeholder: "••••••••") {
                Group {
                    if showConfirmPassword {
                        TextField("••••••••", text: $confirmPassword)
                    } else {
                        SecureField("••••••••", text: $confirmPassword)
                    }
                }
                .focused($focusedField, equals: .confirm)
            }
            .validationState(
                confirmPassword.isEmpty ? .idle :
                    passwordsMatch ? .valid : .invalid("Passwords don't match")
            )

            // Terms agreement note
            Text("By creating an account you agree to FBLA's Terms of Service and Privacy Policy.")
                .font(FBLAFonts.caption(12))
                .foregroundColor(FBLAColors.navyBlue.opacity(0.5))
                .multilineTextAlignment(.center)
        }
    }

    // MARK: Helpers

    private var stepTitle: String {
        ["Create Account", "Your Chapter", "Set Password"][currentStep]
    }
    private var stepSubtitle: String {
        ["Tell us about yourself", "Connect to your FBLA chapter", "Secure your account"][currentStep]
    }
    private var stepIsValid: Bool {
        [step0Valid, step1Valid, step2Valid][currentStep]
    }

    private func handleNext() {
        FBLAHaptics.impact(.light)
        focusedField = nil
        if currentStep < 2 {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                currentStep += 1
            }
        } else {
            createAccount()
        }
    }

    private func createAccount() {
        isLoading = true
        authManager.signUp(
            email: email.trimmingCharacters(in: .whitespaces),
            password: password,
            name: fullName.trimmingCharacters(in: .whitespaces),
            chapter: chapter.trimmingCharacters(in: .whitespaces),
            grade: grade
        ) { success in
            isLoading = false
            if success { FBLAHaptics.success() } else { FBLAHaptics.error() }
        }
    }
}

// MARK: Labeled Input Field

struct LabeledInputField<Content: View>: View {
    let label: String
    let icon: String
    let placeholder: String
    @ViewBuilder let content: () -> Content
    var state: ValidationState = .idle

    enum ValidationState {
        case idle, valid, invalid(String)
    }

    func validationState(_ s: ValidationState) -> LabeledInputField {
        var copy = self
        copy.state = s
        return copy
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(label, systemImage: icon)
                .font(FBLAFonts.bodyMedium(13))
                .foregroundColor(FBLAColors.navyBlue.opacity(0.6))

            content()
                .fblaTextField()
                .overlay(alignment: .trailing) {
                    switch state {
                    case .valid:
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(FBLAColors.successGreen)
                            .padding(.trailing, 14)
                    case .invalid:
                        Image(systemName: "exclamationmark.circle.fill")
                            .foregroundColor(FBLAColors.errorRed)
                            .padding(.trailing, 14)
                    case .idle:
                        EmptyView()
                    }
                }

            if case .invalid(let msg) = state {
                Label(msg, systemImage: "exclamationmark.circle")
                    .font(FBLAFonts.caption(12))
                    .foregroundColor(FBLAColors.errorRed)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: stateKey)
    }

    private var stateKey: Int {
        switch state {
        case .idle: return 0
        case .valid: return 1
        case .invalid: return 2
        }
    }
}

// MARK: Password Strength

struct PasswordStrengthView: View {
    let password: String

    private var strength: Int {
        var s = 0
        if password.count >= 8 { s += 1 }
        if password.contains(where: \.isUppercase) { s += 1 }
        if password.contains(where: \.isNumber) { s += 1 }
        if password.contains(where: { "!@#$%^&*".contains($0) }) { s += 1 }
        return s
    }
    private var label: String { ["Weak", "Fair", "Good", "Strong"][min(strength, 3)] }
    private var color: Color { [FBLAColors.errorRed, FBLAColors.warningOrange, FBLAColors.goldAccent, FBLAColors.successGreen][min(strength, 3)] }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                ForEach(0..<4) { i in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(i < strength ? color : Color.gray.opacity(0.2))
                        .frame(height: 4)
                        .animation(.easeInOut(duration: 0.25), value: strength)
                }
            }
            Text("Password strength: \(label)")
                .font(FBLAFonts.caption(12))
                .foregroundColor(color)
        }
    }
}
