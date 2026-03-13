//
//  HomeView.swift
//  FBLA
//
//  Created by Geonhee Shin on 3/07/26.
//

import SwiftUI
import Combine
import FirebaseFirestore

struct HomeView: View {
    @EnvironmentObject var authManager: AuthManager
    @StateObject private var viewModel = HomeViewModel()
    @State private var showingQuestion = false

    var body: some View {
        NavigationStack {
            ZStack {
                FBLAColors.creamBg.ignoresSafeArea()

                VStack(spacing: 0) {
                    homeHeader

                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 16) {
                            challengeHeroCard
                                .padding(.horizontal, 16)
                                .padding(.top, 14)

                            WeekStripView()
                                .padding(.horizontal, 16)

                            quickLinksSection
                                .padding(.horizontal, 16)

                            upcomingSection
                                .padding(.horizontal, 16)

                            Spacer(minLength: 100)
                        }
                    }
                    .refreshable { viewModel.loadData(uid: authManager.currentUser?.uid ?? "") }
                }
            }
            .ignoresSafeArea(edges: .top)
            .navigationBarHidden(true)
            .sheet(isPresented: $showingQuestion) {
                QuestionSheetView(
                    viewModel: viewModel,
                    uid: authManager.currentUser?.uid ?? ""
                )
            }
            .onAppear {
                viewModel.loadData(uid: authManager.currentUser?.uid ?? "")
            }
        }
    }

    // MARK: Header

    private var homeHeader: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                FBLAColors.navyBlue
                    .frame(height: geo.size.height + geo.safeAreaInsets.top)
                    .offset(y: -geo.safeAreaInsets.top)

                // Subtle decorative ellipse
                Ellipse()
                    .fill(FBLAColors.goldAccent.opacity(0.07))
                    .frame(width: 340, height: 160)
                    .offset(x: 80, y: 30)

                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(greetingText)
                            .font(FBLAFonts.body(12))
                            .foregroundColor(.white.opacity(0.55))
                        Text(authManager.currentUser?.name.components(separatedBy: " ").first ?? "Member")
                            .font(FBLAFonts.display(20))
                            .foregroundColor(.white)
                    }

                    Spacer()

                    ZStack {
                        Circle()
                            .fill(FBLAColors.goldGradient)
                            .frame(width: 42, height: 42)
                        Text(authManager.currentUser?.initials ?? "?")
                            .font(FBLAFonts.bodyBold(15))
                            .foregroundColor(FBLAColors.navyBlue)
                    }
                    .shadow(color: FBLAColors.goldAccent.opacity(0.4), radius: 6)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 14)
            }
        }
        .frame(height: 110)
    }

    // MARK: Challenge

    private var challengeHeroCard: some View {
        Button { showingQuestion = true } label: {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(LinearGradient(
                        colors: [FBLAColors.navyBlue, FBLAColors.navyBlue.opacity(0.75)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))

                Circle()
                    .fill(Color.white.opacity(0.06))
                    .frame(width: 160, height: 160)
                    .offset(x: 60, y: -50)

                Text("?")
                    .font(.system(size: 72, weight: .bold, design: .rounded))
                    .foregroundColor(.white.opacity(0.2))
                    .offset(x: -20, y: 16)

                VStack(alignment: .leading, spacing: 12) {
                    Text("Daily\nchallenge")
                        .font(FBLAFonts.display(30))
                        .foregroundColor(.white)
                        .lineSpacing(2)

                    if let q = viewModel.questionOfDay {
                        Text(q.category)
                            .font(FBLAFonts.body(13))
                            .foregroundColor(.white.opacity(0.7))
                    } else {
                        Text("Loading…")
                            .font(FBLAFonts.body(13))
                            .foregroundColor(.white.opacity(0.45))
                    }

                    HStack(spacing: 10) {
                        HStack(spacing: 4) {
                            Image(systemName: "flame.fill")
                                .foregroundColor(FBLAColors.goldAccent)
                                .font(.system(size: 12))
                            Text("\(authManager.currentUser?.eventsAttended.count ?? 4)")
                                .font(FBLAFonts.bodyBold(13))
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.white.opacity(0.15))
                        .clipShape(Capsule())

                        HStack(spacing: 5) {
                            Circle()
                                .fill(viewModel.hasAnsweredToday ? FBLAColors.successGreen : Color.white.opacity(0.35))
                                .frame(width: 9, height: 9)
                            Circle()
                                .fill(Color.white.opacity(0.2))
                                .frame(width: 9, height: 9)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.white.opacity(0.15))
                        .clipShape(Capsule())
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(24)
            }
        }
        .buttonStyle(PlainButtonStyle())
        .frame(height: 190)
        .shadow(color: FBLAColors.navyBlue.opacity(0.22), radius: 18, x: 0, y: 8)
    }

    // MARK: Quick Links

    private var quickLinksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Links")
                .font(FBLAFonts.bodyBold(17))
                .foregroundColor(FBLAColors.navyBlue)

            HStack(spacing: 12) {
                QuickLinkTile(icon: "chart.bar.fill",  label: "Leaderboard", iconColor: FBLAColors.successGreen, destination: AnyView(NewsView()))
                QuickLinkTile(icon: "book.closed.fill", label: "Resources",   iconColor: Color.purple,           destination: AnyView(ResourcesView()))
                QuickLinkTile(icon: "person.3.fill",   label: "Study Group",  iconColor: FBLAColors.goldAccent,  destination: AnyView(NewsView()))
            }
        }
    }

    // MARK: Upcoming Events

    private var upcomingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Upcoming")
                    .font(FBLAFonts.bodyBold(17))
                    .foregroundColor(FBLAColors.navyBlue)
                Spacer()
                NavigationLink(destination: CalendarView()) {
                    Text("See All")
                        .font(FBLAFonts.body(13))
                        .foregroundColor(FBLAColors.goldAccent)
                }
            }

            if viewModel.upcomingEvents.isEmpty {
                Text("No upcoming events")
                    .font(FBLAFonts.body(14))
                    .foregroundColor(FBLAColors.navyBlue.opacity(0.4))
                    .padding(.vertical, 8)
            } else {
                VStack(spacing: 10) {
                    ForEach(viewModel.upcomingEvents.prefix(5)) { event in
                        UpcomingEventRow(event: event)
                    }
                }
            }
        }
    }

    // MARK: Helpers

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 0..<12: return "Good morning,"
        case 12..<17: return "Good afternoon,"
        default:      return "Good evening,"
        }
    }
}

// MARK: Week Strip

struct WeekStripView: View {
    @State private var selectedDay: Int

    private let calendar = Calendar.current
    private let days: [(label: String, number: Int, date: Date)]
    private let todayNumber: Int

    init() {
        let today = Date()
        let cal = Calendar.current
        let weekday = cal.component(.weekday, from: today)
        let startOffset = -(weekday - 1)
        let dayLetters = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        var d: [(String, Int, Date)] = []
        for i in 0..<7 {
            let date = cal.date(byAdding: .day, value: startOffset + i, to: today)!
            let num  = cal.component(.day, from: date)
            let wdIdx = cal.component(.weekday, from: date) - 1
            d.append((dayLetters[wdIdx], num, date))
        }
        days = d
        todayNumber  = cal.component(.day, from: today)
        _selectedDay = State(initialValue: cal.component(.day, from: today))
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(days, id: \.number) { item in
                VStack(spacing: 6) {
                    Text(item.label)
                        .font(FBLAFonts.caption(11))
                        .foregroundColor(FBLAColors.navyBlue.opacity(0.4))

                    ZStack {
                        if item.number == todayNumber - 1 {
                            Circle()
                                .fill(FBLAColors.goldAccent)
                                .frame(width: 36, height: 36)
                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)
                        } else {
                            Circle()
                                .fill(circleColor(for: item.number))
                                .frame(width: 36, height: 36)
                            Text("\(item.number)")
                                .font(FBLAFonts.bodyBold(14))
                                .foregroundColor(textColor(for: item.number))
                        }
                    }
                    .onTapGesture {
                        withAnimation(.spring(response: 0.3)) { selectedDay = item.number }
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 10)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: FBLAColors.navyBlue.opacity(0.06), radius: 8, x: 0, y: 3)
    }

    private func circleColor(for day: Int) -> Color {
        day == selectedDay ? FBLAColors.navyBlue : Color.clear
    }

    private func textColor(for day: Int) -> Color {
        if day == selectedDay { return .white }
        if day < todayNumber  { return FBLAColors.navyBlue.opacity(0.3) }
        return FBLAColors.navyBlue.opacity(0.65)
    }
}

// MARK: Quick Link Tile

struct QuickLinkTile: View {
    let icon: String
    let label: String
    let iconColor: Color
    let destination: AnyView

    var body: some View {
        NavigationLink(destination: destination) {
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(iconColor)
                        .frame(width: 52, height: 52)
                    Image(systemName: icon)
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                }
                Text(label)
                    .font(FBLAFonts.caption(13))
                    .foregroundColor(FBLAColors.navyBlue)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: FBLAColors.navyBlue.opacity(0.06), radius: 8, x: 0, y: 3)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: Upcoming Event Row

struct UpcomingEventRow: View {
    let event: FBLAEvent

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(event.type.color)
                    .frame(width: 46, height: 46)
                Image(systemName: event.type.icon)
                    .font(.system(size: 18))
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(event.title)
                    .font(FBLAFonts.bodyMedium(14))
                    .foregroundColor(FBLAColors.navyBlue)
                    .lineLimit(1)

                Text(eventDateString)
                    .font(FBLAFonts.caption(12))
                    .foregroundColor(FBLAColors.navyBlue.opacity(0.45))
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(FBLAColors.navyBlue.opacity(0.25))
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(color: FBLAColors.navyBlue.opacity(0.05), radius: 6, x: 0, y: 2)
    }

    private var eventDateString: String {
        let f = DateFormatter()
        f.dateFormat = "MMMM d, yyyy"
        return f.string(from: event.startDate)
    }
}

// MARK: Question Sheet

struct QuestionSheetView: View {
    @ObservedObject var viewModel: HomeViewModel
    let uid: String
    @Environment(\.dismiss) private var dismiss

    private let optionLetters = ["A", "B", "C", "D"]
    @State private var selectedIdx: Int? = nil
    @State private var showingAnswer = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    if viewModel.isLoadingQuestion {
                        HStack { Spacer(); FBLALoadingView(); Spacer() }.padding(40)
                    } else if let q = viewModel.questionOfDay {

                        HStack(spacing: 10) {
                            Text(q.category)
                                .font(FBLAFonts.caption(12))
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 5)
                                .background(FBLAColors.navyBlue)
                                .clipShape(Capsule())

                            HStack(spacing: 4) {
                                Image(systemName: "circle.fill").font(.system(size: 7))
                                Text(q.difficulty.rawValue).font(FBLAFonts.caption(12))
                            }
                            .foregroundColor(q.difficulty.color)

                            Spacer()

                            if viewModel.hasAnsweredToday {
                                Text("\(q.totalResponses) responses")
                                    .font(FBLAFonts.caption(12))
                                    .foregroundColor(FBLAColors.navyBlue.opacity(0.4))
                            }
                        }

                        Text(q.question)
                            .font(FBLAFonts.serif(18))
                            .foregroundColor(FBLAColors.navyBlue)
                            .lineSpacing(5)
                            .fixedSize(horizontal: false, vertical: true)

                        VStack(spacing: 10) {
                            ForEach(0..<q.options.count, id: \.self) { idx in
                                AnswerOptionButton(
                                    letter: optionLetters[idx],
                                    text: q.options[idx],
                                    state: optionState(for: idx, question: q),
                                    distribution: viewModel.hasAnsweredToday ? q.responseDistribution[idx] : nil
                                ) {
                                    if !viewModel.hasAnsweredToday && !showingAnswer {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            selectedIdx = idx
                                        }
                                    }
                                }
                            }
                        }

                        if !viewModel.hasAnsweredToday && !showingAnswer {
                            Button {
                                guard let sel = selectedIdx else { return }
                                FBLAHaptics.impact(.medium)
                                withAnimation { showingAnswer = true }
                                viewModel.submitAnswer(sel, uid: uid)
                            } label: {
                                Text("Submit Answer")
                                    .fblaPrimaryButton(isEnabled: selectedIdx != nil)
                            }
                            .disabled(selectedIdx == nil)
                        }

                        if viewModel.hasAnsweredToday || showingAnswer {
                            let correct = viewModel.hasAnsweredToday
                                ? (viewModel.userAnswerIndex == q.correctIndex)
                                : (selectedIdx == q.correctIndex)

                            VStack(alignment: .leading, spacing: 10) {
                                HStack(spacing: 8) {
                                    Image(systemName: correct ? "checkmark.circle.fill" : "xmark.circle.fill")
                                        .foregroundColor(correct ? FBLAColors.successGreen : FBLAColors.errorRed)
                                    Text(correct ? "Correct! Well done." : "Not quite. The answer is \(optionLetters[q.correctIndex]).")
                                        .font(FBLAFonts.bodyMedium(14))
                                        .foregroundColor(correct ? FBLAColors.successGreen : FBLAColors.errorRed)
                                }

                                Text(q.explanation)
                                    .font(FBLAFonts.body(14))
                                    .foregroundColor(FBLAColors.navyBlue.opacity(0.7))
                                    .lineSpacing(3)

                                VStack(alignment: .leading, spacing: 6) {
                                    Text("How others answered:")
                                        .font(FBLAFonts.caption(12))
                                        .foregroundColor(FBLAColors.navyBlue.opacity(0.5))

                                    ForEach(0..<q.options.count, id: \.self) { idx in
                                        HStack(spacing: 8) {
                                            Text(optionLetters[idx])
                                                .font(FBLAFonts.bodyBold(12))
                                                .foregroundColor(FBLAColors.navyBlue)
                                                .frame(width: 18)

                                            GeometryReader { geo in
                                                ZStack(alignment: .leading) {
                                                    RoundedRectangle(cornerRadius: 4)
                                                        .fill(Color.gray.opacity(0.1))
                                                    RoundedRectangle(cornerRadius: 4)
                                                        .fill(idx == q.correctIndex
                                                              ? FBLAColors.successGreen.opacity(0.7)
                                                              : FBLAColors.navyBlue.opacity(0.15))
                                                        .frame(width: geo.size.width * CGFloat(q.responseDistribution[idx]))
                                                        .animation(.spring(response: 0.5).delay(Double(idx) * 0.08),
                                                                   value: q.responseDistribution[idx])
                                                }
                                            }
                                            .frame(height: 18)

                                            Text("\(Int(q.responseDistribution[idx] * 100))%")
                                                .font(FBLAFonts.caption(12))
                                                .foregroundColor(FBLAColors.navyBlue.opacity(0.6))
                                                .frame(width: 34, alignment: .trailing)
                                        }
                                    }
                                }
                                .padding(.top, 4)
                            }
                            .padding(16)
                            .background(FBLAColors.navyBlue.opacity(0.04))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .transition(.opacity.combined(with: .scale(scale: 0.97)))
                        }

                    } else {
                        Text("No question available today.")
                            .font(FBLAFonts.body(15))
                            .foregroundColor(FBLAColors.navyBlue.opacity(0.5))
                    }
                }
                .padding(20)
            }
            .background(FBLAColors.creamBg.ignoresSafeArea())
            .navigationTitle("Daily Challenge")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(FBLAFonts.bodyMedium(15))
                        .foregroundColor(FBLAColors.navyBlue)
                }
            }
            .onAppear {
                if viewModel.hasAnsweredToday { selectedIdx = viewModel.userAnswerIndex }
            }
        }
    }

    private func optionState(for idx: Int, question: QuestionOfDay) -> AnswerOptionButton.OptionState {
        if !viewModel.hasAnsweredToday && !showingAnswer {
            return selectedIdx == idx ? .selected : .idle
        }
        if idx == question.correctIndex { return .correct }
        let chosen = viewModel.hasAnsweredToday ? viewModel.userAnswerIndex : selectedIdx
        if idx == chosen { return .incorrect }
        return .idle
    }
}

// MARK: Answer Option Button

struct AnswerOptionButton: View {
    let letter: String
    let text: String
    let state: OptionState
    let distribution: Double?
    let action: () -> Void

    enum OptionState { case idle, selected, correct, incorrect }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Text(letter)
                    .font(FBLAFonts.bodyBold(13))
                    .foregroundColor(letterFg)
                    .frame(width: 30, height: 30)
                    .background(letterBg)
                    .clipShape(Circle())

                Text(text)
                    .font(FBLAFonts.body(14))
                    .foregroundColor(FBLAColors.navyBlue)
                    .multilineTextAlignment(.leading)
                    .lineLimit(3)

                Spacer()

                switch state {
                case .correct:
                    Image(systemName: "checkmark.circle.fill").foregroundColor(FBLAColors.successGreen)
                case .incorrect:
                    Image(systemName: "xmark.circle.fill").foregroundColor(FBLAColors.errorRed)
                default:
                    EmptyView()
                }
            }
            .padding(12)
            .background(buttonBg)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(borderColor, lineWidth: 1.5)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .animation(.spring(response: 0.3), value: state)
    }

    private var letterFg: Color {
        switch state {
        case .selected:  return FBLAColors.navyBlue
        case .correct:   return .white
        case .incorrect: return .white
        case .idle:      return FBLAColors.navyBlue.opacity(0.6)
        }
    }
    private var letterBg: Color {
        switch state {
        case .selected:  return FBLAColors.goldAccent.opacity(0.2)
        case .correct:   return FBLAColors.successGreen
        case .incorrect: return FBLAColors.errorRed
        case .idle:      return FBLAColors.navyBlue.opacity(0.08)
        }
    }
    private var buttonBg: Color {
        switch state {
        case .selected:  return FBLAColors.goldAccent.opacity(0.06)
        case .correct:   return FBLAColors.successGreen.opacity(0.08)
        case .incorrect: return FBLAColors.errorRed.opacity(0.06)
        case .idle:      return Color.white
        }
    }
    private var borderColor: Color {
        switch state {
        case .selected:  return FBLAColors.goldAccent
        case .correct:   return FBLAColors.successGreen
        case .incorrect: return FBLAColors.errorRed
        case .idle:      return Color.gray.opacity(0.15)
        }
    }
}

// MARK: Stat Pill

struct StatPill: View {
    let value: String
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon).font(.system(size: 18)).foregroundColor(color)
            Text(value).font(FBLAFonts.display(22)).foregroundColor(FBLAColors.navyBlue)
            Text(label).font(FBLAFonts.caption(12)).foregroundColor(FBLAColors.navyBlue.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: FBLAColors.navyBlue.opacity(0.06), radius: 8, x: 0, y: 3)
    }
}

// MARK: Home ViewModel

class HomeViewModel: ObservableObject {
    @Published var questionOfDay: QuestionOfDay?
    @Published var upcomingEvents: [FBLAEvent] = []
    @Published var chapterMemberCount: String = "—"
    @Published var isLoadingQuestion = true
    @Published var hasAnsweredToday = false
    @Published var userAnswerIndex: Int? = nil

    private let db = Firestore.firestore()
    private var uid: String = ""

    func loadData(uid: String) {
        self.uid = uid
        loadQuestionOfDay()
        loadUpcomingEvents()
    }

    private func loadQuestionOfDay() {
        let today = Calendar.current.startOfDay(for: Date())
        let category = inferUserCategory()
        db.collection("questionsOfDay")
            .whereField("date", isGreaterThanOrEqualTo: today)
            .whereField("category", isEqualTo: category)
            .order(by: "date")
            .limit(to: 1)
            .getDocuments { [weak self] snapshot, _ in
                guard let self = self else { return }
                if let doc = snapshot?.documents.first,
                   let q = try? doc.data(as: QuestionOfDay.self) {
                    DispatchQueue.main.async {
                        self.isLoadingQuestion = false
                        self.questionOfDay = q
                        if let answer = q.responses[self.uid] {
                            self.hasAnsweredToday = true
                            self.userAnswerIndex = answer
                        }
                    }
                } else {
                    self.db.collection("questionsOfDay")
                        .whereField("date", isGreaterThanOrEqualTo: today)
                        .order(by: "date")
                        .limit(to: 1)
                        .getDocuments { [weak self] snapshot2, _ in
                            guard let self = self else { return }
                            DispatchQueue.main.async {
                                self.isLoadingQuestion = false
                                if let doc = snapshot2?.documents.first,
                                   let q = try? doc.data(as: QuestionOfDay.self) {
                                    self.questionOfDay = q
                                    if let answer = q.responses[self.uid] {
                                        self.hasAnsweredToday = true
                                        self.userAnswerIndex = answer
                                    }
                                } else {
                                    self.questionOfDay = self.sampleQuestion(for: category)
                                    self.hasAnsweredToday = false
                                }
                            }
                        }
                }
            }
    }

    private func inferUserCategory() -> String {
        let categories = [
            "Software Development", "Coding & Programming", "Business Management",
            "Economics", "Accounting", "Marketing", "Entrepreneurship", "Public Speaking"
        ]
        let dayIndex = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return categories[(dayIndex - 1) % categories.count]
    }

    private func sampleQuestion(for category: String) -> QuestionOfDay {
        let bank: [String: QuestionOfDay] = [
            "Software Development": QuestionOfDay(
                id: "sd1",
                question: "Which software development methodology delivers working software in short iterations called 'sprints'?",
                options: ["Waterfall", "Agile / Scrum", "RAD", "Spiral"],
                correctIndex: 1,
                explanation: "Agile/Scrum breaks work into time-boxed sprints (usually 1–4 weeks) to deliver incremental, working software and allow rapid response to change.",
                category: "Software Development",
                difficulty: .medium,
                date: Date(),
                responses: ["demo1": 1, "demo2": 1, "demo3": 0, "demo4": 1, "demo5": 2]
            ),
            "Coding & Programming": QuestionOfDay(
                id: "cp1",
                question: "What is the time complexity of a binary search algorithm on a sorted array?",
                options: ["O(n)", "O(n²)", "O(log n)", "O(1)"],
                correctIndex: 2,
                explanation: "Binary search halves the search space each step, giving O(log n) time complexity.",
                category: "Coding & Programming",
                difficulty: .medium,
                date: Date(),
                responses: ["demo1": 2, "demo2": 0, "demo3": 2, "demo4": 2]
            ),
            "Business Management": QuestionOfDay(
                id: "bm1",
                question: "Which management theory focuses on satisfying employee needs in a hierarchy from basic to self-actualization?",
                options: ["Taylor's Scientific Management", "Maslow's Hierarchy of Needs", "McGregor's Theory X/Y", "Herzberg's Two-Factor Theory"],
                correctIndex: 1,
                explanation: "Maslow's Hierarchy of Needs (1943) arranges human motivations from physiological basics up through safety, belonging, esteem, and self-actualization.",
                category: "Business Management",
                difficulty: .medium,
                date: Date(),
                responses: ["demo1": 1, "demo2": 1, "demo3": 2, "demo4": 1, "demo5": 1, "demo6": 0]
            ),
            "Economics": QuestionOfDay(
                id: "ec1",
                question: "Which of the following best describes the concept of 'opportunity cost'?",
                options: [
                    "The monetary cost of purchasing a good",
                    "The value of the next-best alternative forgone when making a decision",
                    "The total cost of production including all inputs",
                    "The cost of missed opportunities due to competition"
                ],
                correctIndex: 1,
                explanation: "Opportunity cost is the value of what you give up when choosing one option over another.",
                category: "Economics",
                difficulty: .medium,
                date: Date(),
                responses: ["demo1": 1, "demo2": 0, "demo3": 1, "demo4": 2, "demo5": 1, "demo6": 1, "demo7": 3, "demo8": 1]
            ),
            "Accounting": QuestionOfDay(
                id: "ac1",
                question: "Which accounting equation is the foundation of double-entry bookkeeping?",
                options: [
                    "Revenue − Expenses = Net Income",
                    "Assets = Liabilities + Equity",
                    "Cash In − Cash Out = Net Cash Flow",
                    "Gross Profit = Revenue − COGS"
                ],
                correctIndex: 1,
                explanation: "Assets = Liabilities + Owner's Equity ensures the balance sheet always balances.",
                category: "Accounting",
                difficulty: .easy,
                date: Date(),
                responses: ["demo1": 1, "demo2": 1, "demo3": 1, "demo4": 0]
            ),
            "Marketing": QuestionOfDay(
                id: "mk1",
                question: "The 4 Ps of the marketing mix are Product, Price, Place, and:",
                options: ["Promotion", "People", "Process", "Profit"],
                correctIndex: 0,
                explanation: "E. Jerome McCarthy's 4 Ps framework (1960) covers Product, Price, Place, and Promotion.",
                category: "Marketing",
                difficulty: .easy,
                date: Date(),
                responses: ["demo1": 0, "demo2": 0, "demo3": 1, "demo4": 0, "demo5": 0]
            ),
            "Entrepreneurship": QuestionOfDay(
                id: "en1",
                question: "A 'lean startup' approach primarily emphasizes:",
                options: [
                    "Raising as much venture capital as possible early",
                    "Building a complete product before launching",
                    "Building-measuring-learning feedback loops with minimal waste",
                    "Hiring a large team before product-market fit"
                ],
                correctIndex: 2,
                explanation: "Eric Ries's Lean Startup method centers on rapid Build-Measure-Learn cycles.",
                category: "Entrepreneurship",
                difficulty: .medium,
                date: Date(),
                responses: ["demo1": 2, "demo2": 2, "demo3": 0, "demo4": 2]
            ),
            "Public Speaking": QuestionOfDay(
                id: "ps1",
                question: "The 'rule of three' in public speaking suggests that ideas presented in groups of three are:",
                options: [
                    "Harder for audiences to remember",
                    "More satisfying, memorable, and effective",
                    "Only appropriate for formal speeches",
                    "Less persuasive than longer lists"
                ],
                correctIndex: 1,
                explanation: "The rule of three is a classic rhetorical principle — triads are naturally satisfying and easier to remember.",
                category: "Public Speaking",
                difficulty: .easy,
                date: Date(),
                responses: ["demo1": 1, "demo2": 1, "demo3": 1, "demo4": 2, "demo5": 1]
            )
        ]
        return bank[category] ?? bank["Economics"]!
    }

    private func loadUpcomingEvents() {
        db.collection("events")
            .whereField("startDate", isGreaterThan: Date())
            .order(by: "startDate")
            .limit(to: 5)
            .getDocuments { [weak self] snapshot, _ in
                guard let self = self else { return }
                DispatchQueue.main.async {
                    if let docs = snapshot?.documents, !docs.isEmpty {
                        self.upcomingEvents = docs.compactMap { try? $0.data(as: FBLAEvent.self) }
                    } else {
                        self.upcomingEvents = FBLAEvent.samples.filter { $0.isUpcoming }
                    }
                }
            }
    }

    func submitAnswer(_ index: Int, uid: String) {
        guard let q = questionOfDay, let qid = q.id else { return }
        userAnswerIndex = index
        hasAnsweredToday = true

        db.collection("questionsOfDay").document(qid).updateData([
            "responses.\(uid)": index
        ])

        var updated = q
        updated.responses[uid] = index
        questionOfDay = updated
    }
}
#Preview {
    HomeView()
}
