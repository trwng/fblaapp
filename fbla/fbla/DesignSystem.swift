//
//  CalendarView.swift
//  FBLA
//
//  Created by Geonhee Shin on 3/06/26.
//

import SwiftUI
import Combine

// MARK: FBLA Colors

enum FBLAColors {
    static let navyBlue      = Color(red: 0/255,   green: 31/255,  blue: 91/255)    // #001F5B
    static let goldAccent    = Color(red: 200/255, green: 146/255, blue: 42/255)    // #C8922A
    static let creamBg       = Color(red: 250/255, green: 247/255, blue: 240/255)   // #FAF7F0
    static let warmWhite     = Color(red: 255/255, green: 253/255, blue: 248/255)
    static let deepNavy      = Color(red: 0/255,   green: 18/255,  blue: 55/255)    // #001237
    static let lightNavy     = Color(red: 10/255,  green: 56/255,  blue: 128/255)   // #0A3880
    static let goldLight     = Color(red: 240/255, green: 196/255, blue: 100/255)
    static let goldDark      = Color(red: 160/255, green: 110/255, blue: 20/255)
    static let successGreen  = Color(red: 39/255,  green: 174/255, blue: 96/255)
    static let errorRed      = Color(red: 214/255, green: 48/255,  blue: 49/255)
    static let warningOrange = Color(red: 230/255, green: 126/255, blue: 34/255)
    static let subtleGray    = Color(red: 180/255, green: 183/255, blue: 197/255)

    static var primaryText: Color    { navyBlue }
    static var secondaryText: Color  { navyBlue.opacity(0.6) }
    static var cardBackground: Color { Color.white }
    static var navBackground: Color  { navyBlue }
    static var surfaceColor: Color   { creamBg }

    // Gradients
    static let navyGradient = LinearGradient(
        colors: [navyBlue, deepNavy],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let goldGradient = LinearGradient(
        colors: [goldLight, goldAccent, goldDark],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let heroGradient = LinearGradient(
        colors: [deepNavy, navyBlue, lightNavy],
        startPoint: .top,
        endPoint: .bottom
    )
}

// MARK: FBLA Typography

enum FBLAFonts {
    // Display / Headers: SF Pro Display (bold, large)
    static func display(_ size: CGFloat) -> Font {
        .system(size: size, weight: .bold, design: .default)
    }
    static func displayItalic(_ size: CGFloat) -> Font {
        .system(size: size, weight: .bold, design: .default).italic()
    }
    static func serif(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    // Body: SF Pro Text (regular / medium)
    static func body(_ size: CGFloat) -> Font {
        .system(size: size, weight: .regular, design: .default)
    }
    static func bodyMedium(_ size: CGFloat) -> Font {
        .system(size: size, weight: .medium, design: .default)
    }
    static func bodyBold(_ size: CGFloat) -> Font {
        .system(size: size, weight: .semibold, design: .default)
    }
    static func caption(_ size: CGFloat) -> Font {
        .system(size: size, weight: .regular, design: .default)
    }

    // Monospace for stats/numbers
    static func mono(_ size: CGFloat) -> Font {
        .system(size: size, weight: .bold, design: .monospaced)
    }

    // Dynamic type scaled
    static func scaledDisplay(_ size: CGFloat) -> Font {
        .system(size: size, weight: .bold, design: .default)
    }
    static func scaledBody(_ size: CGFloat) -> Font {
        .system(size: size, weight: .regular, design: .default)
    }
}

// MARK: Theme Manager

class ThemeManager: ObservableObject {
    @Published var isDarkMode: Bool = false
    @AppStorage("prefersDarkMode") private var prefersDarkMode: Bool = false

    init() {
        isDarkMode = prefersDarkMode
    }

    var colorScheme: ColorScheme? {
        isDarkMode ? .dark : .light
    }

    func toggle() {
        isDarkMode.toggle()
        prefersDarkMode = isDarkMode
    }
}

// modifieres

struct FBLACardStyle: ViewModifier {
    var padding: CGFloat = 16
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Color.white.opacity(0.95))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: FBLAColors.navyBlue.opacity(0.08), radius: 12, x: 0, y: 4)
    }
}

struct FBLAPrimaryButton: ViewModifier {
    var isEnabled: Bool = true
    func body(content: Content) -> some View {
        content
            .font(FBLAFonts.bodyBold(16))
            .foregroundColor(FBLAColors.navyBlue)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                isEnabled
                ? FBLAColors.goldGradient
                : LinearGradient(colors: [Color.gray.opacity(0.3)], startPoint: .leading, endPoint: .trailing)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .shadow(color: FBLAColors.goldAccent.opacity(isEnabled ? 0.4 : 0), radius: 8, x: 0, y: 4)
    }
}

struct FBLASecondaryButton: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(FBLAFonts.bodyMedium(16))
            .foregroundColor(FBLAColors.goldAccent)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(Color.white.opacity(0.1))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(FBLAColors.goldAccent, lineWidth: 1.5)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct FBLATextField: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(FBLAFonts.body(16))
            .foregroundColor(FBLAColors.navyBlue)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(FBLAColors.goldAccent.opacity(0.3), lineWidth: 1)
            )
            .shadow(color: FBLAColors.navyBlue.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

extension View {
    func fblaCard(padding: CGFloat = 16) -> some View {
        modifier(FBLACardStyle(padding: padding))
    }
    func fblaPrimaryButton(isEnabled: Bool = true) -> some View {
        modifier(FBLAPrimaryButton(isEnabled: isEnabled))
    }
    func fblaSecondaryButton() -> some View {
        modifier(FBLASecondaryButton())
    }
    func fblaTextField() -> some View {
        modifier(FBLATextField())
    }
}

// MARK: Haptics

enum FBLAHaptics {
    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }
    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
    static func error() {
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }
    static func selection() {
        UISelectionFeedbackGenerator().selectionChanged()
    }
}

// MARK: FBLA Badge View

struct FBLARoleBadge: View {
    let role: String
    var body: some View {
        Text(role)
            .font(FBLAFonts.caption(11))
            .foregroundColor(badgeColor.text)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(badgeColor.bg)
            .clipShape(Capsule())
    }
    private var badgeColor: (text: Color, bg: Color) {
        switch role.lowercased() {
        case "president":   return (.white, FBLAColors.goldAccent)
        case "officer":     return (FBLAColors.navyBlue, FBLAColors.goldLight)
        case "adviser":     return (.white, FBLAColors.deepNavy)
        default:            return (FBLAColors.navyBlue, FBLAColors.navyBlue.opacity(0.12))
        }
    }
}

// MARK: Loading Spinner

struct FBLALoadingView: View {
    @State private var isAnimating = false
    var body: some View {
        ZStack {
            Circle()
                .stroke(FBLAColors.goldAccent.opacity(0.2), lineWidth: 3)
                .frame(width: 40, height: 40)
            Circle()
                .trim(from: 0, to: 0.7)
                .stroke(
                    FBLAColors.goldGradient,
                    style: StrokeStyle(lineWidth: 3, lineCap: .round)
                )
                .frame(width: 40, height: 40)
                .rotationEffect(.degrees(isAnimating ? 360 : 0))
                .animation(.linear(duration: 1).repeatForever(autoreverses: false), value: isAnimating)
        }
        .onAppear { isAnimating = true }
    }
}
