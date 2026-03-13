//
//  AuthManager.swift
//  FBLA
//
//  Created by Geonhee Shin on 3/06/26.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore
import Combine

// MARK: FBLAUser Model

struct FBLAUser {
    let uid: String
    var name: String
    var email: String
    var chapter: String
    var grade: String
    var memberSince: String
    var bio: String
    var role: String
    var avatarURL: String
    var awards: [String]
    var eventsAttended: [String]
    var socialLinks: [String: String]

    // Accessibility
    var largeFontMode: Bool
    var highContrastMode: Bool
    var hapticFeedback: Bool
    var notificationsEnabled: Bool

    init(uid: String, name: String, email: String) {
        self.uid = uid
        self.name = name
        self.email = email
        self.chapter = ""
        self.grade = ""
        self.memberSince = String(Calendar.current.component(.year, from: Date()))
        self.bio = ""
        self.role = "Member"
        self.avatarURL = ""
        self.awards = []
        self.eventsAttended = []
        self.socialLinks = [:]
        self.largeFontMode = false
        self.highContrastMode = false
        self.hapticFeedback = true
        self.notificationsEnabled = true
    }

    init?(from dict: [String: Any], uid: String) {
        guard let name = dict["name"] as? String,
              let email = dict["email"] as? String else { return nil }
        self.uid = uid
        self.name = name
        self.email = email
        self.chapter = dict["chapter"] as? String ?? ""
        self.grade = dict["grade"] as? String ?? ""
        self.memberSince = dict["memberSince"] as? String ?? String(Calendar.current.component(.year, from: Date()))
        self.bio = dict["bio"] as? String ?? ""
        self.role = dict["role"] as? String ?? "Member"
        self.avatarURL = dict["avatarURL"] as? String ?? ""
        self.awards = dict["awards"] as? [String] ?? []
        self.eventsAttended = dict["eventsAttended"] as? [String] ?? []
        self.socialLinks = dict["socialLinks"] as? [String: String] ?? [:]
        self.largeFontMode = dict["largeFontMode"] as? Bool ?? false
        self.highContrastMode = dict["highContrastMode"] as? Bool ?? false
        self.hapticFeedback = dict["hapticFeedback"] as? Bool ?? true
        self.notificationsEnabled = dict["notificationsEnabled"] as? Bool ?? true
    }

    var firestoreDict: [String: Any] {
        [
            "name": name,
            "email": email,
            "chapter": chapter,
            "grade": grade,
            "memberSince": memberSince,
            "bio": bio,
            "role": role,
            "avatarURL": avatarURL,
            "awards": awards,
            "eventsAttended": eventsAttended,
            "socialLinks": socialLinks,
            "largeFontMode": largeFontMode,
            "highContrastMode": highContrastMode,
            "hapticFeedback": hapticFeedback,
            "notificationsEnabled": notificationsEnabled
        ]
    }

    var initials: String {
        let parts = name.split(separator: " ")
        let first = parts.first?.prefix(1) ?? ""
        let last = parts.count > 1 ? parts.last?.prefix(1) ?? "" : ""
        return "\(first)\(last)".uppercased()
    }
}

// MARK: AuthManager

class AuthManager: ObservableObject {
    @Published var currentUser: FBLAUser?
    @Published var isAuthenticated: Bool = false
    @Published var isLoading: Bool = true
    @Published var errorMessage: String?

    private let db = Firestore.firestore()
    private var authStateHandle: AuthStateDidChangeListenerHandle?
    private var settingsSaveTask: Task<Void, Never>?

    init() {
        listenToAuthState()
    }

    deinit {
        if let handle = authStateHandle {
            Auth.auth().removeStateDidChangeListener(handle)
        }
    }

    // MARK: Auth State

    private func listenToAuthState() {
        authStateHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            guard let self = self else { return }
            if let user = user {
                self.fetchUserDocument(uid: user.uid)
            } else {
                DispatchQueue.main.async {
                    self.currentUser = nil
                    self.isAuthenticated = false
                    self.isLoading = false
                }
            }
        }
    }

    private func fetchUserDocument(uid: String) {
        db.collection("users").document(uid).getDocument { [weak self] snapshot, error in
            guard let self = self else { return }
            DispatchQueue.main.async {
                if let data = snapshot?.data(), let user = FBLAUser(from: data, uid: uid) {
                    self.currentUser = user
                    self.isAuthenticated = true
                } else if let firebaseUser = Auth.auth().currentUser {
                    let fallback = FBLAUser(
                        uid: uid,
                        name: firebaseUser.displayName ?? "FBLA Member",
                        email: firebaseUser.email ?? ""
                    )
                    self.currentUser = fallback
                    self.isAuthenticated = true
                    self.saveUserProfile()
                }
                self.isLoading = false
            }
        }
    }

    // MARK: Sign Up / Sign In / Sign Out

    func signUp(email: String, password: String, name: String, chapter: String, grade: String, completion: @escaping (Bool) -> Void) {
        errorMessage = nil
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in
            guard let self = self else { return }
            if let error = error {
                DispatchQueue.main.async {
                    self.errorMessage = self.friendlyError(error)
                    completion(false)
                }
                return
            }
            guard let uid = result?.user.uid else { completion(false); return }

            let changeRequest = result?.user.createProfileChangeRequest()
            changeRequest?.displayName = name
            changeRequest?.commitChanges(completion: nil)

            var newUser = FBLAUser(uid: uid, name: name, email: email)
            newUser.chapter = chapter
            newUser.grade = grade

            self.db.collection("users").document(uid).setData(newUser.firestoreDict) { error in
                DispatchQueue.main.async {
                    if let error = error {
                        self.errorMessage = "Account created but profile save failed: \(error.localizedDescription)"
                    }
                    completion(error == nil)
                }
            }
        }
    }

    func signIn(email: String, password: String, completion: @escaping (Bool) -> Void) {
        errorMessage = nil
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] _, error in
            guard let self = self else { return }
            DispatchQueue.main.async {
                if let error = error {
                    self.errorMessage = self.friendlyError(error)
                    completion(false)
                } else {
                    completion(true)
                }
            }
        }
    }

    func signOut() {
        saveUserProfile()
        do {
            try Auth.auth().signOut()
        } catch {
            errorMessage = "Sign out failed: \(error.localizedDescription)"
        }
    }

    func resetPassword(email: String, completion: @escaping (Bool, String?) -> Void) {
        Auth.auth().sendPasswordReset(withEmail: email) { error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(false, error.localizedDescription)
                } else {
                    completion(true, nil)
                }
            }
        }
    }

    // MARK: Profile Updates

    func updateProfile(name: String, chapter: String, grade: String, bio: String, role: String, completion: @escaping (Bool) -> Void) {
        guard var user = currentUser else { completion(false); return }
        user.name = name
        user.chapter = chapter
        user.grade = grade
        user.bio = bio
        user.role = role
        currentUser = user

        db.collection("users").document(user.uid).updateData([
            "name": name,
            "chapter": chapter,
            "grade": grade,
            "bio": bio,
            "role": role
        ]) { error in
            DispatchQueue.main.async {
                completion(error == nil)
            }
        }
    }

    func addAward(_ award: String) {
        guard var user = currentUser else { return }
        user.awards.append(award)
        currentUser = user
        saveUserProfile()
    }

    // MARK: Settings Save (debounced)

    func saveUserProfile() {
        guard let user = currentUser else { return }
        settingsSaveTask?.cancel()
        settingsSaveTask = Task {
            try? await Task.sleep(nanoseconds: 800_000_000)
            guard !Task.isCancelled else { return }
            do {
                try await db.collection("users").document(user.uid).setData(user.firestoreDict, merge: true)
            } catch {
                await MainActor.run {
                    self.errorMessage = "Failed to save profile: \(error.localizedDescription)"
                }
            }
        }
    }

    // MARK: Error Handling

    private func friendlyError(_ error: Error) -> String {
        let code = (error as NSError).code
        switch AuthErrorCode(rawValue: code) {
        case .emailAlreadyInUse:   return "That email is already registered."
        case .invalidEmail:        return "Please enter a valid email address."
        case .weakPassword:        return "Password must be at least 6 characters."
        case .wrongPassword:       return "Incorrect password. Please try again."
        case .userNotFound:        return "No account found with that email."
        case .networkError:        return "Network error. Check your connection."
        default:                   return error.localizedDescription
        }
    }
}
