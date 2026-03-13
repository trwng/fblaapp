//
//  SplashScreenView.swift
//  FBLA
//
//  Created by Geonhee Shin on 3/11/26.
//

import SwiftUI

struct SplashScreenView: View {
    @State private var logoScale: CGFloat = 0.6
    @State private var logoOpacity: Double = 0
    @State private var taglineOpacity: Double = 0
    @State private var shimmerOffset: CGFloat = -200

    var body: some View {
        ZStack {
            // Background
            FBLAColors.navyGradient
                .ignoresSafeArea()

            Circle()
                .stroke(FBLAColors.goldAccent.opacity(0.15), lineWidth: 1)
                .frame(width: 320, height: 320)

            Circle()
                .stroke(FBLAColors.goldAccent.opacity(0.08), lineWidth: 1)
                .frame(width: 420, height: 420)

            VStack(spacing: 28) {
                // PLACEHOLDER
                ZStack {
                    Circle()
                        .fill(FBLAColors.goldGradient)
                        .frame(width: 110, height: 110)
                        .shadow(color: FBLAColors.goldAccent.opacity(0.6), radius: 24, x: 0, y: 8)

                    VStack(spacing: 2) {
                        Text("FBLA")
                            .font(FBLAFonts.display(22))
                            .foregroundColor(FBLAColors.navyBlue)
                        Text("•MBE•")
                            .font(FBLAFonts.caption(9))
                            .foregroundColor(FBLAColors.navyBlue.opacity(0.8))
                            .kerning(3)
                    }
                }
                .scaleEffect(logoScale)
                .opacity(logoOpacity)

                VStack(spacing: 8) {
                    Text("Future Business")
                        .font(FBLAFonts.display(28))
                        .foregroundColor(.white)
                    Text("Leaders of America")
                        .font(FBLAFonts.display(28))
                        .foregroundColor(FBLAColors.goldAccent)
                }
                .opacity(logoOpacity)

                Text("Member Engagement Platform")
                    .font(FBLAFonts.body(14))
                    .foregroundColor(.white.opacity(0.6))
                    .kerning(1.5)
                    .opacity(taglineOpacity)
            }

            // Bottom loader
            VStack {
                Spacer()
                FBLALoadingView()
                    .opacity(taglineOpacity)
                    .padding(.bottom, 60)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7)) {
                logoScale = 1.0
                logoOpacity = 1.0
            }
            withAnimation(.easeOut(duration: 0.6).delay(0.5)) {
                taglineOpacity = 1.0
            }
        }
    }
}
