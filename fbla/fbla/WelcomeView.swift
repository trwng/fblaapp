//
//  WelcomeView.swift
//  FBLA
//
//  Created by Geonhee Shin on 3/11/26.
//

import SwiftUI

struct WelcomeView: View {
    @State private var showSignIn = false
    @State private var showSignUp = false
    @State private var contentOffset: CGFloat = 60
    @State private var contentOpacity: Double = 0

    var body: some View {
        NavigationStack {
            ZStack {
                FBLAColors.heroGradient
                    .ignoresSafeArea()

                GeometryReader { geo in
                    ZStack {
                        Circle()
                            .fill(FBLAColors.goldAccent.opacity(0.07))
                            .frame(width: 340)
                            .offset(x: geo.size.width - 80, y: -100)

                        Circle()
                            .fill(FBLAColors.goldAccent.opacity(0.04))
                            .frame(width: 500)
                            .offset(x: geo.size.width - 60, y: -140)

                        Circle()
                            .fill(FBLAColors.goldAccent.opacity(0.05))
                            .frame(width: 260)
                            .offset(x: -80, y: geo.size.height - 80)
                    }
                }
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    Spacer()

                    // Logo
                    VStack(spacing: 20) {
                        // Shield emblem
                        ZStack {
                            Circle()
                                .fill(FBLAColors.goldAccent.opacity(0.2))
                                .frame(width: 130, height: 130)
                                .blur(radius: 20)

                            Circle()
                                .fill(FBLAColors.goldGradient)
                                .frame(width: 100, height: 100)

                            VStack(spacing: 0) {
                                Text("FBLA")
                                    .font(FBLAFonts.display(24))
                                    .foregroundColor(FBLAColors.navyBlue)
                                Text("—MBE—")
                                    .font(FBLAFonts.caption(8))
                                    .foregroundColor(FBLAColors.navyBlue.opacity(0.75))
                                    .kerning(2)
                            }
                        }
                        .shadow(color: FBLAColors.goldAccent.opacity(0.5), radius: 20, x: 0, y: 8)

                        VStack(spacing: 6) {
                            Text("Future Business")
                                .font(FBLAFonts.display(32))
                                .foregroundColor(.white)
                            Text("Leaders of America")
                                .font(FBLAFonts.display(32))
                                .foregroundColor(FBLAColors.goldAccent)
                        }

                        Text("YOUR CHAPTER. YOUR FUTURE.")
                            .font(FBLAFonts.caption(12))
                            .foregroundColor(.white.opacity(0.55))
                            .kerning(2.5)
                    }

                    Spacer()

                    // Feature highlights
                    VStack(spacing: 12) {
                        FeatureRow(icon: "calendar.badge.clock", text: "Events & Competition Reminders")
                        FeatureRow(icon: "newspaper.fill",       text: "Chapter News & Announcements")
                        FeatureRow(icon: "folder.fill",          text: "FBLA Resources & Documents")
                        FeatureRow(icon: "trophy.fill",          text: "Awards & Achievement Tracking")
                    }
                    .padding(.horizontal, 32)

                    Spacer()

                    // CTA Buttons
                    VStack(spacing: 14) {
                        Button {
                            FBLAHaptics.impact(.medium)
                            showSignUp = true
                        } label: {
                            Text("Get Started")
                                .fblaPrimaryButton()
                        }

                        Button {
                            FBLAHaptics.impact(.light)
                            showSignIn = true
                        } label: {
                            Text("Sign In to Existing Account")
                                .fblaSecondaryButton()
                        }

                        Text("By continuing, you agree to FBLA's\nTerms of Use & Privacy Policy")
                            .font(FBLAFonts.caption(11))
                            .foregroundColor(.white.opacity(0.4))
                            .multilineTextAlignment(.center)
                            .padding(.top, 4)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 48)
                }
                .offset(y: contentOffset)
                .opacity(contentOpacity)
            }
            .navigationDestination(isPresented: $showSignIn) {
                SignInView()
            }
            .navigationDestination(isPresented: $showSignUp) {
                SignUpView()
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.1)) {
                contentOffset = 0
                contentOpacity = 1
            }
        }
    }
}

// MARK: Feature Row

private struct FeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(FBLAColors.goldAccent)
                .frame(width: 36, height: 36)
                .background(FBLAColors.goldAccent.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            Text(text)
                .font(FBLAFonts.body(15))
                .foregroundColor(.white.opacity(0.85))

            Spacer()
        }
    }
}
