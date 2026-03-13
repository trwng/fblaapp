//
//  SignInView.swift
//  FBLA
//
//  Created by Geonhee Shin on 3/11/26.
//

import SwiftUI

struct SignInView: View {
    @EnvironmentObject var authManager: AuthManager
    @Environment(\.dismiss) var dismiss

    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var showForgotPassword = false
    @State private var showPassword = false
    @State private var shakeEmail = false
    @State private var shakePassword = false
    @FocusState private var focusedField: Field?

    enum Field { case email, password }

    // Validation
    private var emailValid: Bool {
        email.contains("@") && email.contains(".")
    }
    private var canSubmit: Bool {
        emailValid && password.count >= 6
    }

    var body: some View {
        ZStack {
            FBLAColors.heroGradient.ignoresSafeArea()

            // Decorative accent
            Circle()
                .fill(FBLAColors.goldAccent.opacity(0.06))
                .frame(width: 400)
                .offset(x: 150, y: -200)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 52))
                            .foregroundStyle(FBLAColors.goldGradient)
                            .padding(.bottom, 4)
                            .padding(.top, 20)

                        Text("Welcome Back")
                            .font(FBLAFonts.display(30))
                            .foregroundColor(.white)

                        Text("Sign in to your FBLA account")
                            .font(FBLAFonts.body(15))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    .padding(.bottom, 40)

                    // Form card
                    VStack(spacing: 20) {
                        // Email
                        VStack(alignment: .leading, spacing: 6) {
                            Label("Email Address", systemImage: "envelope")
                                .font(FBLAFonts.bodyMedium(13))
                                .foregroundColor(FBLAColors.navyBlue.opacity(0.6))

                            TextField("you@school.edu", text: $email)
                                .fblaTextField()
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .focused($focusedField, equals: .email)
                                .modifier(ShakeModifier(trigger: shakeEmail))
                        }

                        // Password
                        VStack(alignment: .leading, spacing: 6) {
                            Label("Password", systemImage: "lock")
                                .font(FBLAFonts.bodyMedium(13))
                                .foregroundColor(FBLAColors.navyBlue.opacity(0.6))

                            ZStack(alignment: .trailing) {
                                Group {
                                    if showPassword {
                                        TextField("••••••••", text: $password)
                                    } else {
                                        SecureField("••••••••", text: $password)
                                    }
                                }
                                .fblaTextField()
                                .focused($focusedField, equals: .password)
                                .modifier(ShakeModifier(trigger: shakePassword))

                                Button {
                                    showPassword.toggle()
                                } label: {
                                    Image(systemName: showPassword ? "eye.slash" : "eye")
                                        .foregroundColor(FBLAColors.navyBlue.opacity(0.4))
                                        .padding(.trailing, 16)
                                }
                            }
                        }

                        // Error
                        if let error = authManager.errorMessage {
                            HStack(spacing: 8) {
                                Image(systemName: "exclamationmark.circle.fill")
                                Text(error)
                                    .font(FBLAFonts.body(13))
                            }
                            .foregroundColor(FBLAColors.errorRed)
                            .padding(12)
                            .background(FBLAColors.errorRed.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }

                        // Forgot Password
                        Button {
                            showForgotPassword = true
                        } label: {
                            Text("Forgot Password?")
                                .font(FBLAFonts.body(14))
                                .foregroundColor(FBLAColors.goldAccent)
                        }
                        .frame(maxWidth: .infinity, alignment: .trailing)

                        // Sign In Button
                        Button {
                            signIn()
                        } label: {
                            Group {
                                if isLoading {
                                    HStack(spacing: 10) {
                                        ProgressView()
                                            .tint(FBLAColors.navyBlue)
                                        Text("Signing In...")
                                    }
                                } else {
                                    Text("Sign In")
                                }
                            }
                            .fblaPrimaryButton(isEnabled: canSubmit)
                        }
                        .disabled(!canSubmit || isLoading)
                    }
                    .padding(24)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .shadow(color: FBLAColors.navyBlue.opacity(0.2), radius: 24, x: 0, y: 8)
                    .padding(.horizontal, 20)

                    Spacer(minLength: 60)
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
        .sheet(isPresented: $showForgotPassword) {
            ForgotPasswordSheet()
        }
    }

    private func signIn() {
        focusedField = nil
        guard canSubmit else {
            if !emailValid { withAnimation(.default) { shakeEmail = true }; DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { shakeEmail = false } }
            if password.count < 6 { withAnimation(.default) { shakePassword = true }; DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { shakePassword = false } }
            return
        }
        isLoading = true
        authManager.signIn(email: email.trimmingCharacters(in: .whitespaces), password: password) { success in
            isLoading = false
            if success { FBLAHaptics.success() } else { FBLAHaptics.error() }
        }
    }
}

// MARK: Shake Modifier

struct ShakeModifier: AnimatableModifier {
    var trigger: Bool
    @State private var shakeOffset: CGFloat = 0

    var animatableData: CGFloat {
        get { shakeOffset }
        set { shakeOffset = newValue }
    }

    func body(content: Content) -> some View {
        content
            .offset(x: shakeOffset)
            .onChange(of: trigger) {
                guard trigger else { return }
                withAnimation(.easeInOut(duration: 0.05).repeatCount(6, autoreverses: true)) {
                    shakeOffset = 8
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    shakeOffset = 0
                }
            }
    }
}

// MARK: Forgot Password Sheet

struct ForgotPasswordSheet: View {
    @EnvironmentObject var authManager: AuthManager
    @Environment(\.dismiss) var dismiss
    @State private var email = ""
    @State private var sent = false
    @State private var isLoading = false
    @State private var errorMsg = ""

    var body: some View {
        NavigationStack {
            ZStack {
                FBLAColors.creamBg.ignoresSafeArea()

                VStack(spacing: 24) {
                    Image(systemName: "key.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(FBLAColors.goldGradient)
                        .padding(.top, 20)

                    VStack(spacing: 8) {
                        Text("Reset Password")
                            .font(FBLAFonts.display(24))
                            .foregroundColor(FBLAColors.navyBlue)
                        Text("Enter your email to receive a reset link")
                            .font(FBLAFonts.body(15))
                            .foregroundColor(FBLAColors.navyBlue.opacity(0.6))
                            .multilineTextAlignment(.center)
                    }

                    if sent {
                        VStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 40))
                                .foregroundColor(FBLAColors.successGreen)
                            Text("Reset link sent! Check your inbox.")
                                .font(FBLAFonts.body(15))
                                .foregroundColor(FBLAColors.navyBlue)
                                .multilineTextAlignment(.center)
                        }
                        .padding(20)
                        .fblaCard()
                        .padding(.horizontal, 24)
                    } else {
                        VStack(spacing: 16) {
                            TextField("your@email.com", text: $email)
                                .fblaTextField()
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)

                            if !errorMsg.isEmpty {
                                Text(errorMsg)
                                    .font(FBLAFonts.body(13))
                                    .foregroundColor(FBLAColors.errorRed)
                            }

                            Button {
                                isLoading = true
                                authManager.resetPassword(email: email) { success, err in
                                    isLoading = false
                                    if success { sent = true } else { errorMsg = err ?? "An error occurred" }
                                }
                            } label: {
                                Group {
                                    if isLoading { ProgressView().tint(FBLAColors.navyBlue) }
                                    else { Text("Send Reset Link") }
                                }
                                .fblaPrimaryButton(isEnabled: !email.isEmpty)
                            }
                            .disabled(email.isEmpty || isLoading)
                        }
                        .padding(.horizontal, 24)
                    }

                    Spacer()
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(FBLAFonts.bodyMedium(15))
                        .foregroundColor(FBLAColors.navyBlue)
                }
            }
        }
    }
}
