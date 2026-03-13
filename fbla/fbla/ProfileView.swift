//
//  ProfileView.swift
//  FBLA
//
//  Created by Geonhee Shin on 3/08/26.
//

import SwiftUI
import FirebaseFirestore

struct ProfileView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var showEditProfile = false
    @State private var showSettings = false
    @State private var showSignOutAlert = false
    @State private var selectedTab = 0

    var body: some View {
        NavigationStack {
            ZStack {
                FBLAColors.creamBg.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        profileHero

                        VStack(spacing: 20) {
                            profileTabSelector
                                .padding(.horizontal, 20)

                            switch selectedTab {
                            case 0: statsAndBioTab
                            case 1: awardsTab
                            case 2: eventsTab
                            default: EmptyView()
                            }

                            profileActions

                            Spacer(minLength: 100)
                        }
                        .padding(.top, 20)
                    }
                }
                .ignoresSafeArea(edges: .top)
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showEditProfile) {
                EditProfileSheet()
            }
            .sheet(isPresented: $showSettings) {
                SettingsSheet()
            }
            .alert("Sign Out?", isPresented: $showSignOutAlert) {
                Button("Sign Out", role: .destructive) { authManager.signOut() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("You will be returned to the welcome screen.")
            }
        }
    }

    // MARK: Hero

    private var profileHero: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                FBLAColors.navyGradient
                    .frame(height: geo.size.height + geo.safeAreaInsets.top)
                    .offset(y: -geo.safeAreaInsets.top)

                Circle()
                    .fill(FBLAColors.goldAccent.opacity(0.06))
                    .frame(width: 300)
                    .offset(x: geo.size.width - 80, y: -40)

                VStack(spacing: 12) {
                    HStack {
                        Button { showSettings = true } label: {
                            Image(systemName: "gear")
                                .font(.system(size: 20))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        Spacer()
                        Button { showEditProfile = true } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "pencil")
                                    .font(.system(size: 12))
                                Text("Edit Profile")
                                    .font(FBLAFonts.body(13))
                            }
                            .foregroundColor(FBLAColors.navyBlue)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 7)
                            .background(FBLAColors.goldGradient)
                            .clipShape(Capsule())
                        }
                    }
                    .padding(.horizontal, 24)

                    // Avatar
                    ZStack {
                        Circle()
                            .fill(FBLAColors.goldAccent.opacity(0.2))
                            .frame(width: 100, height: 100)
                        Circle()
                            .fill(FBLAColors.goldGradient)
                            .frame(width: 90, height: 90)
                        Text(authManager.currentUser?.initials ?? "?")
                            .font(FBLAFonts.display(32))
                            .foregroundColor(FBLAColors.navyBlue)
                    }
                    .shadow(color: FBLAColors.goldAccent.opacity(0.5), radius: 14, x: 0, y: 5)

                    // Name & role
                    VStack(spacing: 5) {
                        Text(authManager.currentUser?.name ?? "FBLA Member")
                            .font(FBLAFonts.display(22))
                            .foregroundColor(.white)

                        HStack(spacing: 8) {
                            FBLARoleBadge(role: authManager.currentUser?.role ?? "Member")
                            if let grade = authManager.currentUser?.grade, !grade.isEmpty {
                                Text("•").foregroundColor(.white.opacity(0.3))
                                Text(grade)
                                    .font(FBLAFonts.body(13))
                                    .foregroundColor(.white.opacity(0.6))
                            }
                        }

                        if let chapter = authManager.currentUser?.chapter, !chapter.isEmpty {
                            HStack(spacing: 5) {
                                Image(systemName: "building.2")
                                    .font(.system(size: 11))
                                Text(chapter)
                                    .font(FBLAFonts.body(13))
                            }
                            .foregroundColor(FBLAColors.goldAccent.opacity(0.9))
                        }

                        Text("Member since \(authManager.currentUser?.memberSince ?? "2024")")
                            .font(FBLAFonts.caption(12))
                            .foregroundColor(.white.opacity(0.4))
                    }

                    // Social links
                    if let links = authManager.currentUser?.socialLinks, !links.isEmpty {
                        HStack(spacing: 12) {
                            ForEach(Array(links), id: \.key) { platform, _ in
                                if let plt = NewsArticle.SocialPlatform(rawValue: platform) {
                                    Image(systemName: plt.icon)
                                        .font(.system(size: 15))
                                        .foregroundColor(plt.color)
                                        .frame(width: 34, height: 34)
                                        .background(plt.color.opacity(0.15))
                                        .clipShape(Circle())
                                }
                            }
                        }
                    }
                }
                .padding(.bottom, 12)
                .padding(.horizontal, 0)
            }
        }
        .frame(height: 350)
    }

    // MARK: Tab Selector

    private var profileTabSelector: some View {
        HStack(spacing: 0) {
            ForEach(["Overview", "Awards", "Events"].indices, id: \.self) { i in
                Button {
                    withAnimation(.spring(response: 0.3)) {
                        selectedTab = i
                        FBLAHaptics.selection()
                    }
                } label: {
                    Text(["Overview", "Awards", "Events"][i])
                        .font(FBLAFonts.bodyMedium(14))
                        .foregroundColor(selectedTab == i ? FBLAColors.navyBlue : FBLAColors.navyBlue.opacity(0.4))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                }
            }
        }
        .overlay(alignment: .bottom) {
            GeometryReader { geo in
                RoundedRectangle(cornerRadius: 2)
                    .fill(FBLAColors.goldAccent)
                    .frame(width: geo.size.width / 3, height: 3)
                    .offset(x: CGFloat(selectedTab) * geo.size.width / 3)
                    .animation(.spring(response: 0.4), value: selectedTab)
            }
            .frame(height: 3)
        }
        .padding(.bottom, 1)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(color: FBLAColors.navyBlue.opacity(0.07), radius: 8)
    }

    // MARK: Stats & Bio Tab

    private var statsAndBioTab: some View {
        VStack(spacing: 16) {
            // Stats
            HStack(spacing: 12) {
                StatPill(
                    value: "\(authManager.currentUser?.eventsAttended.count ?? 0)",
                    label: "Events",
                    icon: "calendar.badge.checkmark",
                    color: FBLAColors.navyBlue
                )
                StatPill(
                    value: "\(authManager.currentUser?.awards.count ?? 0)",
                    label: "Awards",
                    icon: "trophy.fill",
                    color: FBLAColors.goldAccent
                )
                StatPill(
                    value: "\(Calendar.current.component(.year, from: Date()) - (Int(authManager.currentUser?.memberSince ?? "2024") ?? 2024))",
                    label: "Yrs Active",
                    icon: "star.fill",
                    color: FBLAColors.successGreen
                )
            }
            .padding(.horizontal, 20)

            // Bio
            if let bio = authManager.currentUser?.bio, !bio.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Label("About Me", systemImage: "person.text.rectangle")
                        .font(FBLAFonts.bodyBold(15))
                        .foregroundColor(FBLAColors.navyBlue)

                    Text(bio)
                        .font(FBLAFonts.body(15))
                        .foregroundColor(FBLAColors.navyBlue.opacity(0.75))
                        .lineSpacing(4)
                }
                .padding(20)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: FBLAColors.navyBlue.opacity(0.06), radius: 8)
                .padding(.horizontal, 20)
            }

            // Member info card
            VStack(spacing: 14) {
                infoRow(icon: "envelope.fill", label: "Email", value: authManager.currentUser?.email ?? "—")
                Divider()
                infoRow(icon: "building.2.fill", label: "Chapter", value: authManager.currentUser?.chapter ?? "—")
                Divider()
                infoRow(icon: "graduationcap.fill", label: "Grade", value: authManager.currentUser?.grade ?? "—")
                Divider()
                infoRow(icon: "calendar.badge.clock", label: "Member Since", value: authManager.currentUser?.memberSince ?? "—")
            }
            .padding(20)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: FBLAColors.navyBlue.opacity(0.06), radius: 8)
            .padding(.horizontal, 20)
        }
    }

    // MARK: Awards Tab

    private var awardsTab: some View {
        VStack(alignment: .leading, spacing: 16) {
            let awards = authManager.currentUser?.awards ?? []

            if awards.isEmpty {
                VStack(spacing: 12) {
                    EmptyStateView(icon: "trophy", message: "No awards yet")
                    Text("Compete in FBLA events to earn awards!")
                        .font(FBLAFonts.body(14))
                        .foregroundColor(FBLAColors.navyBlue.opacity(0.4))
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 20)
                .padding(.horizontal, 20)
            } else {
                VStack(spacing: 10) {
                    ForEach(awards.indices, id: \.self) { i in
                        AwardRow(awardText: awards[i])
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    // MARK: Events Tab

    private var eventsTab: some View {
        VStack(spacing: 10) {
            let events = authManager.currentUser?.eventsAttended ?? []
            if events.isEmpty {
                EmptyStateView(icon: "calendar.badge.checkmark", message: "No events attended yet")
                    .padding(.top, 20)
                    .padding(.horizontal, 20)
            } else {
                ForEach(events, id: \.self) { event in
                    HStack(spacing: 12) {
                        Circle()
                            .fill(FBLAColors.goldAccent.opacity(0.15))
                            .frame(width: 40, height: 40)
                            .overlay(
                                Image(systemName: "calendar.badge.checkmark")
                                    .font(.system(size: 16))
                                    .foregroundColor(FBLAColors.goldAccent)
                            )

                        Text(event)
                            .font(FBLAFonts.body(15))
                            .foregroundColor(FBLAColors.navyBlue)

                        Spacer()
                    }
                    .padding(14)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .shadow(color: FBLAColors.navyBlue.opacity(0.05), radius: 6)
                }
                .padding(.horizontal, 20)
            }
        }
    }

    // MARK: Actions

    private var profileActions: some View {
        VStack(spacing: 12) {
            Button {
                FBLAHaptics.impact(.light)
                showSettings = true
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "gear")
                        .frame(width: 28)
                        .foregroundColor(FBLAColors.navyBlue)
                    Text("Settings & Accessibility")
                        .font(FBLAFonts.body(15))
                        .foregroundColor(FBLAColors.navyBlue)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundColor(FBLAColors.navyBlue.opacity(0.3))
                        .font(.system(size: 13))
                }
                .padding(18)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .shadow(color: FBLAColors.navyBlue.opacity(0.06), radius: 8)
            }

            Button {
                FBLAHaptics.impact(.medium)
                showSignOutAlert = true
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .frame(width: 28)
                        .foregroundColor(FBLAColors.errorRed)
                    Text("Sign Out")
                        .font(FBLAFonts.body(15))
                        .foregroundColor(FBLAColors.errorRed)
                    Spacer()
                }
                .padding(18)
                .background(FBLAColors.errorRed.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(FBLAColors.errorRed.opacity(0.2), lineWidth: 1)
                )
            }
        }
        .padding(.horizontal, 20)
    }

    private func infoRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(FBLAColors.goldAccent)
                .frame(width: 24)
            Text(label)
                .font(FBLAFonts.caption(13))
                .foregroundColor(FBLAColors.navyBlue.opacity(0.5))
                .frame(width: 80, alignment: .leading)
            Spacer()
            Text(value)
                .font(FBLAFonts.bodyMedium(14))
                .foregroundColor(FBLAColors.navyBlue)
                .lineLimit(1)
        }
    }
}

// MARK: Award Row

struct AwardRow: View {
    let awardText: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "trophy.fill")
                .foregroundColor(FBLAColors.goldAccent)
                .font(.system(size: 18))
                .frame(width: 36, height: 36)
                .background(FBLAColors.goldAccent.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            Text(awardText)
                .font(FBLAFonts.body(14))
                .foregroundColor(FBLAColors.navyBlue)

            Spacer()
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: FBLAColors.navyBlue.opacity(0.05), radius: 6)
    }
}

// MARK: Edit Profile Sheet

struct EditProfileSheet: View {
    @EnvironmentObject var authManager: AuthManager
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var chapter = ""
    @State private var grade = ""
    @State private var bio = ""
    @State private var role = ""
    @State private var instagram = ""
    @State private var twitter = ""
    @State private var linkedin = ""
    @State private var isSaving = false
    @State private var newAward = ""
    @State private var showAddAward = false

    private let grades = ["9th Grade", "10th Grade", "11th Grade", "12th Grade", "College", "Alumni"]
    private let roles = ["Member", "Officer", "President", "Secretary", "Treasurer", "Historian", "Adviser"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Personal Information") {
                    LabeledContent("Name") {
                        TextField("Full Name", text: $name)
                            .multilineTextAlignment(.trailing)
                    }

                    LabeledContent("Chapter") {
                        TextField("School / Chapter", text: $chapter)
                            .multilineTextAlignment(.trailing)
                    }

                    Picker("Grade", selection: $grade) {
                        ForEach(grades, id: \.self) { Text($0).tag($0) }
                    }

                    Picker("Role", selection: $role) {
                        ForEach(roles, id: \.self) { Text($0).tag($0) }
                    }
                }

                Section("Bio") {
                    TextEditor(text: $bio)
                        .frame(minHeight: 80)
                }

                Section("Social Media (optional)") {
                    HStack {
                        Image(systemName: "camera.fill")
                            .foregroundColor(Color(red: 0.91, green: 0.27, blue: 0.53))
                        TextField("Instagram handle", text: $instagram)
                            .textInputAutocapitalization(.never)
                    }
                    HStack {
                        Image(systemName: "bird.fill")
                            .foregroundColor(Color(red: 0.11, green: 0.63, blue: 0.95))
                        TextField("X (Twitter) handle", text: $twitter)
                            .textInputAutocapitalization(.never)
                    }
                    HStack {
                        Image(systemName: "briefcase.fill")
                            .foregroundColor(Color(red: 0.18, green: 0.47, blue: 0.72))
                        TextField("LinkedIn URL", text: $linkedin)
                            .textInputAutocapitalization(.never)
                    }
                }

                Section("Awards") {
                    let awards = authManager.currentUser?.awards ?? []
                    ForEach(awards, id: \.self) { award in
                        HStack {
                            Image(systemName: "trophy.fill")
                                .foregroundColor(FBLAColors.goldAccent)
                                .font(.system(size: 12))
                            Text(award)
                                .font(FBLAFonts.body(14))
                        }
                    }

                    Button {
                        showAddAward = true
                    } label: {
                        Label("Add Award", systemImage: "plus")
                            .foregroundColor(FBLAColors.goldAccent)
                    }
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(FBLAColors.navyBlue.opacity(0.6))
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        save()
                    } label: {
                        if isSaving { ProgressView().scaleEffect(0.8) }
                        else { Text("Save").fontWeight(.semibold) }
                    }
                    .foregroundColor(FBLAColors.goldAccent)
                    .disabled(isSaving)
                }
            }
            .alert("Add Award", isPresented: $showAddAward) {
                TextField("e.g. 1st Place, Business Plan", text: $newAward)
                Button("Add") {
                    if !newAward.isEmpty {
                        authManager.addAward(newAward)
                        newAward = ""
                    }
                }
                Button("Cancel", role: .cancel) { newAward = "" }
            }
        }
        .onAppear { loadCurrentValues() }
    }

    private func loadCurrentValues() {
        guard let user = authManager.currentUser else { return }
        name = user.name
        chapter = user.chapter
        grade = user.grade
        bio = user.bio
        role = user.role
        instagram = user.socialLinks["Instagram"] ?? ""
        twitter = user.socialLinks["X (Twitter)"] ?? ""
        linkedin = user.socialLinks["LinkedIn"] ?? ""
    }

    private func save() {
        isSaving = true

        // Build social links
        var socialLinks: [String: String] = [:]
        if !instagram.isEmpty { socialLinks["Instagram"] = instagram }
        if !twitter.isEmpty { socialLinks["X (Twitter)"] = twitter }
        if !linkedin.isEmpty { socialLinks["LinkedIn"] = linkedin }

        // Update auth manager
        if var user = authManager.currentUser {
            user.socialLinks = socialLinks
            authManager.currentUser = user
        }

        authManager.updateProfile(name: name, chapter: chapter, grade: grade, bio: bio, role: role) { success in
            isSaving = false
            if success {
                FBLAHaptics.success()
                dismiss()
            } else {
                FBLAHaptics.error()
            }
        }
    }
}

// MARK: Settings Sheet

struct SettingsSheet: View {
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    Toggle("Dark Mode", isOn: Binding(
                        get: { themeManager.isDarkMode },
                        set: { _ in themeManager.toggle() }
                    ))

                    if var user = authManager.currentUser {
                        Toggle("Large Font Mode", isOn: Binding(
                            get: { user.largeFontMode },
                            set: { val in
                                user.largeFontMode = val
                                authManager.currentUser = user
                                authManager.saveUserProfile()
                            }
                        ))

                        Toggle("High Contrast Mode", isOn: Binding(
                            get: { user.highContrastMode },
                            set: { val in
                                user.highContrastMode = val
                                authManager.currentUser = user
                                authManager.saveUserProfile()
                            }
                        ))
                    }
                }

                Section("Notifications") {
                    if var user = authManager.currentUser {
                        Toggle("Enable Notifications", isOn: Binding(
                            get: { user.notificationsEnabled },
                            set: { val in
                                user.notificationsEnabled = val
                                authManager.currentUser = user
                                authManager.saveUserProfile()
                            }
                        ))

                        Toggle("Haptic Feedback", isOn: Binding(
                            get: { user.hapticFeedback },
                            set: { val in
                                user.hapticFeedback = val
                                authManager.currentUser = user
                                authManager.saveUserProfile()
                            }
                        ))
                    }
                }

                Section("About") {
                    LabeledContent("App Version", value: "1.0.0")
                    LabeledContent("FBLA Member Platform", value: "2024-25")
                    Link("FBLA Website", destination: URL(string: "https://fbla.org")!)
                    Link("Privacy Policy", destination: URL(string: "https://fbla.org/privacy")!)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(FBLAColors.navyBlue)
                        .fontWeight(.semibold)
                }
            }
        }
    }
}
