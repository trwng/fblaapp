//
//  CalendarView.swift
//  FBLA
//
//  Created by Geonhee Shin on 3/07/26.
//

import SwiftUI
import Combine
import FirebaseFirestore

struct CalendarView: View {
    @StateObject private var viewModel = CalendarViewModel()
    @State private var selectedDate = Date()
    @State private var currentMonth = Date()
    @State private var showAddEvent = false
    @State private var selectedEvent: FBLAEvent? = nil

    private var selectedDayEvents: [FBLAEvent] {
        viewModel.events.filter {
            Calendar.current.isDate($0.startDate, inSameDayAs: selectedDate)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                FBLAColors.creamBg.ignoresSafeArea()

                VStack(spacing: 0) {
                    calendarHeader

                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 16) {
                            monthCalendar
                                .padding(.horizontal, 16)
                                .padding(.top, 14)

                            eventsSection
                                .padding(.horizontal, 16)

                            if !viewModel.upcomingDeadlines.isEmpty {
                                deadlinesSection
                                    .padding(.horizontal, 16)
                            }

                            Spacer(minLength: 100)
                        }
                    }
                    .refreshable { viewModel.loadEvents() }
                }
            }
            .ignoresSafeArea(edges: .top)
            .navigationBarHidden(true)
            .onAppear { viewModel.loadEvents() }
            .sheet(isPresented: $showAddEvent) {
                AddEventSheet(onAdd: { event in viewModel.addEvent(event) })
            }
            .sheet(item: $selectedEvent) { event in
                EventDetailSheet(event: event, viewModel: viewModel)
            }
        }
    }

    // MARK: - Header

    private var calendarHeader: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                FBLAColors.navyBlue
                    .frame(height: geo.size.height + geo.safeAreaInsets.top)
                    .offset(y: -geo.safeAreaInsets.top)

                HStack {
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Events & Calendar")
                            .font(FBLAFonts.display(20))
                            .foregroundColor(.white)
                        Text("Competitions, meetings & deadlines")
                            .font(FBLAFonts.body(12))
                            .foregroundColor(.white.opacity(0.55))
                    }
                    Spacer()
                    Button {
                        showAddEvent = true
                        FBLAHaptics.impact(.medium)
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 26))
                            .foregroundStyle(FBLAColors.goldGradient)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 14)
            }
        }
        .frame(height: 100)
    }

    // MARK: Month Calendar

    private var monthCalendar: some View {
        VStack(spacing: 16) {
            // Month navigation
            HStack {
                Button {
                    withAnimation(.spring(response: 0.4)) {
                        currentMonth = Calendar.current.date(byAdding: .month, value: -1, to: currentMonth)!
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .foregroundColor(FBLAColors.navyBlue)
                        .fontWeight(.semibold)
                }

                Spacer()

                Text(monthYearString)
                    .font(FBLAFonts.display(18))
                    .foregroundColor(FBLAColors.navyBlue)

                Spacer()

                Button {
                    withAnimation(.spring(response: 0.4)) {
                        currentMonth = Calendar.current.date(byAdding: .month, value: 1, to: currentMonth)!
                    }
                } label: {
                    Image(systemName: "chevron.right")
                        .foregroundColor(FBLAColors.navyBlue)
                        .fontWeight(.semibold)
                }
            }

            // Day headers
            HStack {
                ForEach(["S","M","T","W","T","F","S"], id: \.self) { d in
                    Text(d)
                        .font(FBLAFonts.bodyMedium(12))
                        .foregroundColor(FBLAColors.navyBlue.opacity(0.4))
                        .frame(maxWidth: .infinity)
                }
            }

            // Grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                ForEach(calendarDays, id: \.self) { date in
                    if let date = date {
                        DayCell(
                            date: date,
                            isSelected: Calendar.current.isDate(date, inSameDayAs: selectedDate),
                            isToday: Calendar.current.isDateInToday(date),
                            hasEvent: viewModel.events.contains { Calendar.current.isDate($0.startDate, inSameDayAs: date) },
                            eventColors: eventsColors(for: date)
                        ) {
                            withAnimation(.spring(response: 0.3)) {
                                selectedDate = date
                                FBLAHaptics.selection()
                            }
                        }
                    } else {
                        Color.clear.frame(height: 40)
                    }
                }
            }
        }
        .padding(20)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: FBLAColors.navyBlue.opacity(0.08), radius: 16, x: 0, y: 4)
    }

    // MARK: Events Section

    private var eventsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(selectedDayLabel)
                        .font(FBLAFonts.bodyBold(17))
                        .foregroundColor(FBLAColors.navyBlue)
                    if !selectedDayEvents.isEmpty {
                        Text("\(selectedDayEvents.count) event\(selectedDayEvents.count > 1 ? "s" : "")")
                            .font(FBLAFonts.body(13))
                            .foregroundColor(FBLAColors.navyBlue.opacity(0.5))
                    }
                }

                Spacer()

                // Event type legend
                HStack(spacing: 10) {
                    ForEach([FBLAEvent.EventType.competition, .meeting, .deadline], id: \.self) { type in
                        HStack(spacing: 4) {
                            Circle().fill(type.color).frame(width: 8, height: 8)
                            Text(type.rawValue)
                                .font(FBLAFonts.caption(11))
                                .foregroundColor(FBLAColors.navyBlue.opacity(0.5))
                        }
                    }
                }
            }

            if selectedDayEvents.isEmpty {
                HStack {
                    Spacer()
                    VStack(spacing: 10) {
                        Image(systemName: "calendar.badge.checkmark")
                            .font(.system(size: 36))
                            .foregroundColor(FBLAColors.navyBlue.opacity(0.15))
                        Text("No events this day")
                            .font(FBLAFonts.body(15))
                            .foregroundColor(FBLAColors.navyBlue.opacity(0.3))
                    }
                    .padding(.vertical, 24)
                    Spacer()
                }
            } else {
                VStack(spacing: 12) {
                    ForEach(selectedDayEvents) { event in
                        EventRow(event: event)
                            .onTapGesture {
                                FBLAHaptics.impact(.light)
                                selectedEvent = event
                            }
                    }
                }
            }

            // Upcoming events list
            Text("All Upcoming Events")
                .font(FBLAFonts.bodyBold(17))
                .foregroundColor(FBLAColors.navyBlue)
                .padding(.top, 8)

            VStack(spacing: 12) {
                ForEach(viewModel.events.filter { $0.isUpcoming }.sorted { $0.startDate < $1.startDate }) { event in
                    EventRow(event: event)
                        .onTapGesture {
                            FBLAHaptics.impact(.light)
                            selectedEvent = event
                        }
                }
            }
        }
    }

    // MARK: Deadlines Section

    private var deadlinesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Upcoming Deadlines", systemImage: "exclamationmark.circle.fill")
                .font(FBLAFonts.bodyBold(17))
                .foregroundColor(FBLAColors.errorRed)

            VStack(spacing: 10) {
                ForEach(viewModel.upcomingDeadlines.prefix(3)) { event in
                    HStack(spacing: 12) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(FBLAColors.errorRed)
                            .font(.system(size: 16))

                        VStack(alignment: .leading, spacing: 2) {
                            Text(event.title)
                                .font(FBLAFonts.bodyMedium(14))
                                .foregroundColor(FBLAColors.navyBlue)
                            Text("Due in \(event.daysUntil) days")
                                .font(FBLAFonts.caption(12))
                                .foregroundColor(FBLAColors.errorRed)
                        }

                        Spacer()

                        Text("\(event.daysUntil)d")
                            .font(FBLAFonts.bodyBold(14))
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(FBLAColors.errorRed)
                            .clipShape(Capsule())
                    }
                    .padding(14)
                    .background(FBLAColors.errorRed.opacity(0.05))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(FBLAColors.errorRed.opacity(0.15), lineWidth: 1)
                    )
                }
            }
        }
    }

    // MARK: Helpers

    private var monthYearString: String {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f.string(from: currentMonth)
    }

    private var selectedDayLabel: String {
        if Calendar.current.isDateInToday(selectedDate) { return "Today" }
        if Calendar.current.isDateInTomorrow(selectedDate) { return "Tomorrow" }
        let f = DateFormatter()
        f.dateFormat = "EEEE, MMM d"
        return f.string(from: selectedDate)
    }

    private var calendarDays: [Date?] {
        guard let monthStart = Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: currentMonth)),
              let range = Calendar.current.range(of: .day, in: .month, for: monthStart) else { return [] }

        let firstWeekday = Calendar.current.component(.weekday, from: monthStart) - 1
        var days: [Date?] = Array(repeating: nil, count: firstWeekday)

        for day in range {
            if let date = Calendar.current.date(byAdding: .day, value: day - 1, to: monthStart) {
                days.append(date)
            }
        }
        return days
    }

    private func eventsColors(for date: Date) -> [Color] {
        viewModel.events
            .filter { Calendar.current.isDate($0.startDate, inSameDayAs: date) }
            .prefix(3)
            .map { $0.type.color }
    }
}

// MARK: Day Cell

struct DayCell: View {
    let date: Date
    let isSelected: Bool
    let isToday: Bool
    let hasEvent: Bool
    let eventColors: [Color]
    let action: () -> Void

    private var dayNumber: String {
        String(Calendar.current.component(.day, from: date))
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Text(dayNumber)
                    .font(FBLAFonts.bodyMedium(14))
                    .foregroundColor(textColor)
                    .frame(width: 34, height: 34)
                    .background(background)
                    .clipShape(Circle())

                if hasEvent {
                    HStack(spacing: 2) {
                        ForEach(eventColors.indices, id: \.self) { i in
                            Circle()
                                .fill(eventColors[i])
                                .frame(width: 4, height: 4)
                        }
                    }
                } else {
                    Spacer().frame(height: 4)
                }
            }
        }
        .animation(.spring(response: 0.3), value: isSelected)
    }

    private var textColor: Color {
        if isSelected { return .white }
        if isToday { return FBLAColors.goldAccent }
        return FBLAColors.navyBlue.opacity(0.8)
    }

    private var background: Color {
        if isSelected { return FBLAColors.navyBlue }
        if isToday { return FBLAColors.goldAccent.opacity(0.15) }
        return .clear
    }
}

// MARK: Event Row

struct EventRow: View {
    let event: FBLAEvent

    var body: some View {
        HStack(spacing: 0) {
            // Type color bar
            Rectangle()
                .fill(event.type.color)
                .frame(width: 4)

            HStack(spacing: 12) {
                // Icon
                Image(systemName: event.type.icon)
                    .font(.system(size: 18))
                    .foregroundColor(event.type.color)
                    .frame(width: 36, height: 36)
                    .background(event.type.color.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                VStack(alignment: .leading, spacing: 3) {
                    Text(event.title)
                        .font(FBLAFonts.bodyMedium(14))
                        .foregroundColor(FBLAColors.navyBlue)
                        .lineLimit(1)

                    HStack(spacing: 6) {
                        Image(systemName: event.isVirtual ? "video.fill" : "location.fill")
                            .font(.system(size: 10))
                        Text(event.location)
                            .font(FBLAFonts.caption(12))
                            .lineLimit(1)
                        Text("•")
                        Text(shortDate(event.startDate))
                            .font(FBLAFonts.caption(12))
                    }
                    .foregroundColor(FBLAColors.navyBlue.opacity(0.5))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    if event.isToday {
                        Text("TODAY")
                            .font(FBLAFonts.caption(10))
                            .foregroundColor(.white)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(FBLAColors.errorRed)
                            .clipShape(Capsule())
                    } else if event.isThisWeek {
                        Text("\(event.daysUntil)d")
                            .font(FBLAFonts.bodyBold(13))
                            .foregroundColor(FBLAColors.goldAccent)
                    }

                    Image(systemName: "chevron.right")
                        .font(.system(size: 12))
                        .foregroundColor(FBLAColors.navyBlue.opacity(0.3))
                }
            }
            .padding(14)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(color: FBLAColors.navyBlue.opacity(0.06), radius: 8, x: 0, y: 3)
    }

    private func shortDate(_ d: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "MMM d, h:mm a"
        return f.string(from: d)
    }
}

// MARK: Event Detail Sheet

struct EventDetailSheet: View {
    let event: FBLAEvent
    @ObservedObject var viewModel: CalendarViewModel
    @EnvironmentObject var authManager: AuthManager
    @Environment(\.dismiss) var dismiss
    @State private var showQuestions = false

    private var hasRSVP: Bool {
        guard let uid = authManager.currentUser?.uid else { return false }
        return event.attendees.contains(uid)
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // Hero
                    ZStack(alignment: .bottomLeading) {
                        Rectangle()
                            .fill(LinearGradient(
                                colors: [event.type.color, event.type.color.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                            .frame(height: 180)

                        HStack {
                            Spacer()
                            Image(systemName: event.type.icon)
                                .font(.system(size: 80))
                                .foregroundColor(.white.opacity(0.08))
                        }
                        .frame(height: 180)
                        .padding(.trailing, -20)

                        VStack(alignment: .leading, spacing: 6) {
                            Spacer()
                            Text(event.type.rawValue.uppercased())
                                .font(FBLAFonts.caption(11))
                                .foregroundColor(.white.opacity(0.7))
                                .kerning(2)
                            Text(event.title)
                                .font(FBLAFonts.display(22))
                                .foregroundColor(.white)
                        }
                        .padding(20)
                        .frame(height: 180)
                    }

                    VStack(alignment: .leading, spacing: 20) {
                        // Details grid
                        VStack(spacing: 14) {
                            detailRow(icon: "calendar", label: "Date", value: event.formattedDate)
                            detailRow(icon: event.isVirtual ? "video.fill" : "location.fill", label: "Location", value: event.location)
                            detailRow(icon: "person.3.fill", label: "Attendees", value: "\(event.attendees.count) registered")

                            if let deadline = event.registrationDeadline {
                                detailRow(icon: "clock.fill", label: "Reg. Deadline", value: deadlineString(deadline))
                            }
                        }
                        .padding(16)
                        .background(FBLAColors.navyBlue.opacity(0.04))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                        // Description
                        VStack(alignment: .leading, spacing: 8) {
                            Text("About This Event")
                                .font(FBLAFonts.bodyBold(16))
                                .foregroundColor(FBLAColors.navyBlue)
                            Text(event.description)
                                .font(FBLAFonts.body(15))
                                .foregroundColor(FBLAColors.navyBlue.opacity(0.8))
                                .lineSpacing(4)
                        }

                        // RSVP Button
                        Button {
                            guard let uid = authManager.currentUser?.uid else { return }
                            FBLAHaptics.impact(.medium)
                            viewModel.toggleRSVP(eventID: event.id ?? "", uid: uid)
                        } label: {
                            Text(hasRSVP ? "Cancel RSVP" : "RSVP to This Event")
                                .fblaPrimaryButton()
                        }

                        // Practice Questions — competitions & conferences only
                        if event.type == .competition || event.type == .conference {
                            Button {
                                FBLAHaptics.impact(.light)
                                showQuestions = true
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "lightbulb.fill")
                                        .foregroundColor(FBLAColors.goldAccent)
                                    Text("Practice Questions")
                                        .font(FBLAFonts.bodyMedium(15))
                                        .foregroundColor(FBLAColors.navyBlue)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 13))
                                        .foregroundColor(FBLAColors.navyBlue.opacity(0.3))
                                }
                                .padding(16)
                                .background(FBLAColors.goldAccent.opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(FBLAColors.goldAccent.opacity(0.25), lineWidth: 1)
                                )
                            }
                        }

                        // External link
                        if !event.registrationURL.isEmpty, let url = URL(string: event.registrationURL) {
                            Link(destination: url) {
                                HStack {
                                    Image(systemName: "link")
                                    Text("Official Registration")
                                    Spacer()
                                    Image(systemName: "arrow.up.right")
                                }
                                .fblaSecondaryButton()
                            }
                        }

                        Spacer(minLength: 40)
                    }
                    .padding(20)
                }
            }
            .ignoresSafeArea(edges: .top)
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(FBLAColors.navyBlue)
                }
            }
            .sheet(isPresented: $showQuestions) {
                EventQuestionsSheet(event: event)
            }
        }
    }

    private func deadlineString(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f.string(from: date)
    }

    private func detailRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(FBLAColors.goldAccent)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 1) {
                Text(label)
                    .font(FBLAFonts.caption(12))
                    .foregroundColor(FBLAColors.navyBlue.opacity(0.5))
                Text(value)
                    .font(FBLAFonts.bodyMedium(14))
                    .foregroundColor(FBLAColors.navyBlue)
            }
        }
    }
}

// MARK: Add Event Sheet

struct AddEventSheet: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authManager: AuthManager
    let onAdd: (FBLAEvent) -> Void

    @State private var title = ""
    @State private var description = ""
    @State private var type: FBLAEvent.EventType = .meeting
    @State private var startDate = Date()
    @State private var endDate = Date().addingTimeInterval(3600)
    @State private var location = ""
    @State private var isVirtual = false
    @State private var registrationURL = ""

    private var isValid: Bool { !title.isEmpty && !location.isEmpty }

    var body: some View {
        NavigationStack {
            Form {
                Section("Event Details") {
                    TextField("Event Title", text: $title)
                    Picker("Type", selection: $type) {
                        ForEach(FBLAEvent.EventType.allCases, id: \.self) { t in
                            Text(t.rawValue).tag(t)
                        }
                    }
                    TextEditor(text: $description)
                        .frame(minHeight: 80)
                }

                Section("Date & Location") {
                    DatePicker("Start", selection: $startDate)
                    DatePicker("End", selection: $endDate)
                    Toggle("Virtual Event", isOn: $isVirtual)
                    TextField(isVirtual ? "Meeting Link" : "Location", text: $location)
                }

                Section("Optional") {
                    TextField("Registration URL", text: $registrationURL)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                }
            }
            .navigationTitle("Add Event")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(FBLAColors.navyBlue.opacity(0.6))
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        guard isValid else { return }
                        let event = FBLAEvent(
                            id: UUID().uuidString,
                            title: title,
                            description: description,
                            type: type,
                            startDate: startDate,
                            endDate: endDate,
                            location: location,
                            isVirtual: isVirtual,
                            registrationURL: registrationURL,
                            registrationDeadline: nil,
                            attendees: [],
                            reminderDays: [1]
                        )
                        FBLAHaptics.success()
                        onAdd(event)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(isValid ? FBLAColors.goldAccent : .gray)
                    .disabled(!isValid)
                }
            }
        }
    }
}

// MARK: Calendar ViewModel

class CalendarViewModel: ObservableObject {
    @Published var events: [FBLAEvent] = []
    @Published var isLoading = false

    private let db = Firestore.firestore()

    var upcomingDeadlines: [FBLAEvent] {
        events.filter { $0.type == .deadline && $0.daysUntil <= 14 && $0.daysUntil >= 0 }
            .sorted { $0.startDate < $1.startDate }
    }

    func loadEvents() {
        isLoading = true
        db.collection("events")
            .order(by: "startDate")
            .addSnapshotListener { [weak self] snapshot, _ in
                guard let self = self else { return }
                DispatchQueue.main.async {
                    self.isLoading = false
                    if let docs = snapshot?.documents, !docs.isEmpty {
                        self.events = docs.compactMap { try? $0.data(as: FBLAEvent.self) }
                    } else {
                        self.events = FBLAEvent.samples
                    }
                }
            }
    }

    func addEvent(_ event: FBLAEvent) {
        guard let encoded = try? Firestore.Encoder().encode(event) else { return }
        db.collection("events").addDocument(data: encoded) { [weak self] _ in
            self?.loadEvents()
        }
    }

    func toggleRSVP(eventID: String, uid: String) {
        guard let idx = events.firstIndex(where: { $0.id == eventID }) else { return }
        var event = events[idx]
        if event.attendees.contains(uid) {
            event.attendees.removeAll { $0 == uid }
            db.collection("events").document(eventID).updateData(["attendees": event.attendees])
        } else {
            event.attendees.append(uid)
            db.collection("events").document(eventID).updateData(["attendees": FieldValue.arrayUnion([uid])])
        }
        events[idx] = event
    }
}

// MARK: Event Question Model

struct EventQuestion: Identifiable, Codable {
    var id: String = UUID().uuidString
    var question: String
    var options: [String]
    var correctIndex: Int
    var explanation: String
    var responses: [String: Int] = [:]   // uid -> answer index

    var totalResponses: Int { responses.count }
    var correctResponses: Int { responses.values.filter { $0 == correctIndex }.count }
    var accuracy: Double {
        guard totalResponses > 0 else { return 0 }
        return Double(correctResponses) / Double(totalResponses)
    }
    func distribution(for idx: Int) -> Double {
        guard totalResponses > 0 else { return 0 }
        return Double(responses.values.filter { $0 == idx }.count) / Double(totalResponses)
    }
}

// MARK: Event Questions Sheet

struct EventQuestionsSheet: View {
    let event: FBLAEvent
    @EnvironmentObject var authManager: AuthManager
    @Environment(\.dismiss) var dismiss

    @State private var questions: [EventQuestion] = []
    @State private var userAnswers: [String: Int] = [:]    // questionID -> answer
    @State private var showingAnswers: Set<String> = []
    @State private var isLoading = true
    @State private var showAddQuestion = false

    private let db = Firestore.firestore()
    private let letters = ["A","B","C","D"]

    var body: some View {
        NavigationStack {
            ZStack {
                FBLAColors.creamBg.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Sheet header
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Practice Questions")
                                    .font(FBLAFonts.display(18))
                                    .foregroundColor(.white)
                                Text(event.title)
                                    .font(FBLAFonts.body(13))
                                    .foregroundColor(.white.opacity(0.65))
                                    .lineLimit(1)
                            }
                            Spacer()
                            Button {
                                showAddQuestion = true
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundStyle(FBLAColors.goldGradient)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(FBLAColors.navyBlue)

                    if isLoading {
                        Spacer()
                        FBLALoadingView()
                        Spacer()
                    } else if questions.isEmpty {
                        Spacer()
                        VStack(spacing: 12) {
                            Image(systemName: "questionmark.circle")
                                .font(.system(size: 48))
                                .foregroundColor(FBLAColors.navyBlue.opacity(0.2))
                            Text("No questions yet for this event")
                                .font(FBLAFonts.body(16))
                                .foregroundColor(FBLAColors.navyBlue.opacity(0.4))
                            Button {
                                showAddQuestion = true
                            } label: {
                                Text("Add the first question")
                                    .fblaPrimaryButton()
                            }
                            .padding(.horizontal, 40)
                        }
                        Spacer()
                    } else {
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: 16) {
                                // Stats summary bar
                                let answered = userAnswers.count
                                let correct = userAnswers.filter { (qid, ans) in
                                    questions.first(where: { $0.id == qid })?.correctIndex == ans
                                }.count

                                if answered > 0 {
                                    HStack(spacing: 16) {
                                        summaryPill(value: "\(answered)/\(questions.count)", label: "Answered", color: FBLAColors.navyBlue)
                                        summaryPill(value: "\(correct)", label: "Correct", color: FBLAColors.successGreen)
                                        summaryPill(value: answered > 0 ? "\(Int(Double(correct)/Double(answered)*100))%" : "—", label: "Score", color: FBLAColors.goldAccent)
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.top, 14)
                                }

                                ForEach(Array(questions.enumerated()), id: \.element.id) { idx, q in
                                    EventQuestionCard(
                                        number: idx + 1,
                                        question: q,
                                        userAnswer: userAnswers[q.id],
                                        showAnswer: showingAnswers.contains(q.id),
                                        uid: authManager.currentUser?.uid ?? "",
                                        onAnswer: { answerIdx in
                                            submitAnswer(question: q, answerIdx: answerIdx)
                                        }
                                    )
                                    .padding(.horizontal, 16)
                                }

                                Spacer(minLength: 80)
                            }
                            .padding(.top, 8)
                        }
                    }
                }
            }
            .navigationBarHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $showAddQuestion) {
                AddEventQuestionSheet(event: event) { q in
                    questions.append(q)
                    saveQuestion(q)
                }
            }
            .onAppear { loadQuestions() }
        }
    }

    private func summaryPill(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(FBLAFonts.display(18))
                .foregroundColor(color)
            Text(label)
                .font(FBLAFonts.caption(11))
                .foregroundColor(FBLAColors.navyBlue.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: FBLAColors.navyBlue.opacity(0.05), radius: 6)
    }

    private func loadQuestions() {
        guard let eid = event.id else { isLoading = false; return }
        db.collection("events").document(eid).collection("questions")
            .getDocuments { snapshot, _ in
                DispatchQueue.main.async {
                    isLoading = false
                    if let docs = snapshot?.documents, !docs.isEmpty {
                        questions = docs.compactMap { doc -> EventQuestion? in
                            guard let q = try? doc.data(as: EventQuestion.self) else { return nil }
                            return q
                        }
                    } else {
                        // Sample questions for demo
                        questions = sampleQuestions(for: event)
                    }
                    // Load user's prior answers
                    let uid = authManager.currentUser?.uid ?? ""
                    for q in questions {
                        if let ans = q.responses[uid] {
                            userAnswers[q.id] = ans
                            showingAnswers.insert(q.id)
                        }
                    }
                }
            }
    }

    private func submitAnswer(question: EventQuestion, answerIdx: Int) {
        guard let eid = event.id else { return }
        let uid = authManager.currentUser?.uid ?? ""
        userAnswers[question.id] = answerIdx
        showingAnswers.insert(question.id)
        FBLAHaptics.impact(.medium)

        // Update local
        if let idx = questions.firstIndex(where: { $0.id == question.id }) {
            questions[idx].responses[uid] = answerIdx
        }

        // Save to Firestore
        db.collection("events").document(eid)
            .collection("questions").document(question.id)
            .updateData(["responses.\(uid)": answerIdx])
    }

    private func saveQuestion(_ q: EventQuestion) {
        guard let eid = event.id,
              let encoded = try? Firestore.Encoder().encode(q) else { return }
        db.collection("events").document(eid)
            .collection("questions").document(q.id)
            .setData(encoded)
    }

    private func sampleQuestions(for event: FBLAEvent) -> [EventQuestion] {
        switch event.type {
        case .competition:
            return [
                EventQuestion(id: UUID().uuidString,
                    question: "What is the primary purpose of a business plan?",
                    options: ["To secure funding only", "To guide decisions and communicate the concept", "To satisfy legal requirements", "To list all employees"],
                    correctIndex: 1,
                    explanation: "A business plan serves as a roadmap and communicates the concept to stakeholders — not just for funding."),
                EventQuestion(id: UUID().uuidString,
                    question: "Which financial statement reports revenues and expenses over a period?",
                    options: ["Balance Sheet", "Cash Flow Statement", "Income Statement", "Statement of Equity"],
                    correctIndex: 2,
                    explanation: "The Income Statement (P&L) shows revenues, costs, and expenses over a specific time period."),
                EventQuestion(id: UUID().uuidString,
                    question: "In a SWOT analysis, 'T' stands for:",
                    options: ["Technology", "Tactics", "Threats", "Trends"],
                    correctIndex: 2,
                    explanation: "SWOT = Strengths, Weaknesses, Opportunities, Threats — a foundational strategic planning framework."),
                EventQuestion(id: UUID().uuidString,
                    question: "What does ROI stand for?",
                    options: ["Rate of Investment", "Return on Investment", "Revenue Over Income", "Risk of Inventory"],
                    correctIndex: 1,
                    explanation: "ROI (Return on Investment) measures the gain or loss from an investment relative to its cost.")
            ]
        case .conference:
            return [
                EventQuestion(id: UUID().uuidString,
                    question: "FBLA stands for:",
                    options: ["Future Business Leaders of America", "Federal Business Leaders Association", "Future Banking Leaders of America", "Foundation for Business Leadership Awards"],
                    correctIndex: 0,
                    explanation: "FBLA — Future Business Leaders of America — was founded in 1942 to prepare students for careers in business."),
                EventQuestion(id: UUID().uuidString,
                    question: "When was FBLA founded?",
                    options: ["1938", "1942", "1950", "1960"],
                    correctIndex: 1,
                    explanation: "FBLA was founded in 1942 by Hamden L. Forkner at Columbia University."),
                EventQuestion(id: UUID().uuidString,
                    question: "What is the FBLA national magazine called?",
                    options: ["Tomorrow's Business Leader", "Business Weekly", "Future Leader", "The FBLA Digest"],
                    correctIndex: 0,
                    explanation: "'Tomorrow's Business Leader' is the official publication of FBLA-PBL."),
                EventQuestion(id: UUID().uuidString,
                    question: "FBLA-PBL's national headquarters is located in:",
                    options: ["New York, NY", "Washington, D.C.", "Chicago, IL", "Atlanta, GA"],
                    correctIndex: 1,
                    explanation: "FBLA-PBL national headquarters is in Reston, Virginia, near Washington D.C.")
            ]
        default:
            // Only competitions and conferences get practice questions
            return []
        }
    }
}

// MARK: - Event Question Card

struct EventQuestionCard: View {
    let number: Int
    let question: EventQuestion
    let userAnswer: Int?
    let showAnswer: Bool
    let uid: String
    let onAnswer: (Int) -> Void

    @State private var selectedIdx: Int? = nil
    private let letters = ["A","B","C","D"]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Question header
            HStack(alignment: .top, spacing: 10) {
                Text("Q\(number)")
                    .font(FBLAFonts.bodyBold(12))
                    .foregroundColor(.white)
                    .frame(width: 28, height: 28)
                    .background(FBLAColors.navyBlue)
                    .clipShape(Circle())

                Text(question.question)
                    .font(FBLAFonts.bodyMedium(15))
                    .foregroundColor(FBLAColors.navyBlue)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // Options
            VStack(spacing: 7) {
                ForEach(0..<min(question.options.count, 4), id: \.self) { idx in
                    let chosen = userAnswer ?? selectedIdx
                    let isSelected = chosen == idx
                    let isCorrect = idx == question.correctIndex
                    let stateColor: Color = {
                        if !showAnswer && !isSelected { return Color.gray.opacity(0.15) }
                        if !showAnswer && isSelected { return FBLAColors.goldAccent.opacity(0.25) }
                        if isCorrect { return FBLAColors.successGreen.opacity(0.15) }
                        if isSelected { return FBLAColors.errorRed.opacity(0.12) }
                        return Color.gray.opacity(0.06)
                    }()

                    Button {
                        guard userAnswer == nil else { return }
                        selectedIdx = idx
                        onAnswer(idx)
                    } label: {
                        HStack(spacing: 10) {
                            Text(letters[idx])
                                .font(FBLAFonts.bodyBold(12))
                                .foregroundColor(showAnswer && isCorrect ? .white : (isSelected ? FBLAColors.navyBlue : FBLAColors.navyBlue.opacity(0.5)))
                                .frame(width: 26, height: 26)
                                .background(showAnswer && isCorrect ? FBLAColors.successGreen : (isSelected ? FBLAColors.goldAccent.opacity(0.3) : Color.gray.opacity(0.1)))
                                .clipShape(Circle())

                            Text(question.options[idx])
                                .font(FBLAFonts.body(13))
                                .foregroundColor(FBLAColors.navyBlue)
                                .multilineTextAlignment(.leading)

                            Spacer()

                            if showAnswer {
                                if isCorrect {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(FBLAColors.successGreen)
                                        .font(.system(size: 15))
                                } else if isSelected {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(FBLAColors.errorRed)
                                        .font(.system(size: 15))
                                }
                            }
                        }
                        .padding(10)
                        .background(stateColor)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(showAnswer && isCorrect ? FBLAColors.successGreen.opacity(0.4) : Color.clear, lineWidth: 1.5)
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                    .disabled(userAnswer != nil)
                }
            }

            // Explanation
            if showAnswer {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(FBLAColors.navyBlue.opacity(0.5))
                            .font(.system(size: 13))
                        Text("Explanation")
                            .font(FBLAFonts.bodyBold(13))
                            .foregroundColor(FBLAColors.navyBlue.opacity(0.7))
                    }
                    Text(question.explanation)
                        .font(FBLAFonts.body(13))
                        .foregroundColor(FBLAColors.navyBlue.opacity(0.7))
                        .lineSpacing(3)

                    HStack(spacing: 4) {
                        Image(systemName: "person.2.fill")
                            .font(.system(size: 11))
                        Text("\(question.totalResponses) responses • \(Int(question.accuracy * 100))% got it right")
                            .font(FBLAFonts.caption(12))
                    }
                    .foregroundColor(FBLAColors.navyBlue.opacity(0.4))
                }
                .padding(12)
                .background(FBLAColors.navyBlue.opacity(0.04))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: FBLAColors.navyBlue.opacity(0.07), radius: 8, x: 0, y: 3)
        .animation(.spring(response: 0.3), value: showAnswer)
        .onAppear {
            if let ans = userAnswer { selectedIdx = ans }
        }
    }
}

// MARK: Add Event Question Sheet

struct AddEventQuestionSheet: View {
    let event: FBLAEvent
    let onAdd: (EventQuestion) -> Void
    @Environment(\.dismiss) var dismiss

    @State private var questionText = ""
    @State private var optionA = ""
    @State private var optionB = ""
    @State private var optionC = ""
    @State private var optionD = ""
    @State private var correctIndex = 0
    @State private var explanation = ""

    private var isValid: Bool {
        !questionText.isEmpty && !optionA.isEmpty && !optionB.isEmpty &&
        !optionC.isEmpty && !optionD.isEmpty && !explanation.isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Question") {
                    TextEditor(text: $questionText)
                        .frame(minHeight: 70)
                }

                Section("Answer Choices") {
                    HStack { Text("A").foregroundColor(FBLAColors.goldAccent).frame(width: 20); TextField("Option A", text: $optionA) }
                    HStack { Text("B").foregroundColor(FBLAColors.goldAccent).frame(width: 20); TextField("Option B", text: $optionB) }
                    HStack { Text("C").foregroundColor(FBLAColors.goldAccent).frame(width: 20); TextField("Option C", text: $optionC) }
                    HStack { Text("D").foregroundColor(FBLAColors.goldAccent).frame(width: 20); TextField("Option D", text: $optionD) }
                }

                Section("Correct Answer") {
                    Picker("Correct", selection: $correctIndex) {
                        Text("A — \(optionA.isEmpty ? "..." : optionA)").tag(0)
                        Text("B — \(optionB.isEmpty ? "..." : optionB)").tag(1)
                        Text("C — \(optionC.isEmpty ? "..." : optionC)").tag(2)
                        Text("D — \(optionD.isEmpty ? "..." : optionD)").tag(3)
                    }
                    .pickerStyle(.inline)
                }

                Section("Explanation") {
                    TextEditor(text: $explanation)
                        .frame(minHeight: 60)
                }
            }
            .navigationTitle("Add Question")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.secondary)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        let q = EventQuestion(
                            id: UUID().uuidString,
                            question: questionText,
                            options: [optionA, optionB, optionC, optionD],
                            correctIndex: correctIndex,
                            explanation: explanation
                        )
                        FBLAHaptics.success()
                        onAdd(q)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(isValid ? FBLAColors.goldAccent : .gray)
                    .disabled(!isValid)
                }
            }
        }
    }
}
