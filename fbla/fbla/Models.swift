//
//  Models.swift
//  FBLA
//
//  Created by Geonhee Shin on 3/07/26.
//

import SwiftUI
import Combine
import FirebaseFirestore

// MARK: News / Announcement

struct NewsArticle: Identifiable, Codable {
    @DocumentID var id: String?
    var title: String
    var body: String
    var category: NewsCategory
    var imageURL: String
    var authorName: String
    var authorRole: String
    var publishedAt: Date
    var isFeatured: Bool
    var likes: Int
    var tags: [String]
    var socialPlatform: SocialPlatform?
    var socialURL: String?

    enum NewsCategory: String, Codable, CaseIterable {
        case announcement  = "Announcement"
        case competition   = "Competition"
        case scholarship   = "Scholarship"
        case chapter       = "Chapter"
        case national      = "National"
        case social        = "Social Media"

        var color: Color {
            switch self {
            case .announcement:  return FBLAColors.navyBlue
            case .competition:   return FBLAColors.goldAccent
            case .scholarship:   return FBLAColors.successGreen
            case .chapter:       return FBLAColors.lightNavy
            case .national:      return FBLAColors.deepNavy
            case .social:        return Color(red: 0.45, green: 0.27, blue: 0.87)
            }
        }
        var icon: String {
            switch self {
            case .announcement:  return "megaphone.fill"
            case .competition:   return "trophy.fill"
            case .scholarship:   return "graduationcap.fill"
            case .chapter:       return "building.2.fill"
            case .national:      return "flag.fill"
            case .social:        return "antenna.radiowaves.left.and.right"
            }
        }
    }

    enum SocialPlatform: String, Codable {
        case instagram = "Instagram"
        case twitter   = "X (Twitter)"
        case facebook  = "Facebook"
        case linkedin  = "LinkedIn"
        case youtube   = "YouTube"

        var icon: String {
            switch self {
            case .instagram: return "camera.fill"
            case .twitter:   return "bird.fill"
            case .facebook:  return "person.2.fill"
            case .linkedin:  return "briefcase.fill"
            case .youtube:   return "play.rectangle.fill"
            }
        }
        var color: Color {
            switch self {
            case .instagram: return Color(red: 0.91, green: 0.27, blue: 0.53)
            case .twitter:   return Color(red: 0.11, green: 0.63, blue: 0.95)
            case .facebook:  return Color(red: 0.26, green: 0.4, blue: 0.70)
            case .linkedin:  return Color(red: 0.18, green: 0.47, blue: 0.72)
            case .youtube:   return Color(red: 0.86, green: 0.07, blue: 0.07)
            }
        }
    }

    var timeAgo: String {
        let diff = Date().timeIntervalSince(publishedAt)
        if diff < 3600 { return "\(Int(diff / 60))m ago" }
        if diff < 86400 { return "\(Int(diff / 3600))h ago" }
        if diff < 604800 { return "\(Int(diff / 86400))d ago" }
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: publishedAt)
    }

    // Sample data
    static let samples: [NewsArticle] = [
        NewsArticle(
            id: "1",
            title: "State Leadership Conference Registration Now Open",
            body: "Registration for the upcoming State Leadership Conference is now open! Members who wish to compete in individual or team events must register by the deadline. This year's SLC will feature over 60 competitive events...",
            category: .competition,
            imageURL: "",
            authorName: "Chapter Adviser",
            authorRole: "Adviser",
            publishedAt: Date().addingTimeInterval(-7200),
            isFeatured: true,
            likes: 42,
            tags: ["SLC", "Competition", "Registration"],
            socialPlatform: nil,
            socialURL: nil
        ),
        NewsArticle(
            id: "2",
            title: "Business Achievement Award Applications Open",
            body: "Apply now for the prestigious Business Achievement Award. This scholarship recognizes outstanding FBLA members who have demonstrated excellence in business leadership...",
            category: .scholarship,
            imageURL: "",
            authorName: "National FBLA",
            authorRole: "National",
            publishedAt: Date().addingTimeInterval(-86400),
            isFeatured: false,
            likes: 28,
            tags: ["Scholarship", "Award"],
            socialPlatform: nil,
            socialURL: nil
        ),
        NewsArticle(
            id: "3",
            title: "Check out our chapter on Instagram!",
            body: "We've been posting weekly updates, event photos, and member spotlights. Follow us @FBLAChapter for the latest content. Don't forget to tag us in your FBLA moments!",
            category: .social,
            imageURL: "",
            authorName: "Chapter Officers",
            authorRole: "Officer",
            publishedAt: Date().addingTimeInterval(-172800),
            isFeatured: false,
            likes: 67,
            tags: ["Instagram", "Social"],
            socialPlatform: .instagram,
            socialURL: "https://instagram.com"
        )
    ]
}

// MARK: Event / Calendar

struct FBLAEvent: Identifiable, Codable {
    @DocumentID var id: String?
    var title: String
    var description: String
    var type: EventType
    var startDate: Date
    var endDate: Date
    var location: String
    var isVirtual: Bool
    var registrationURL: String
    var registrationDeadline: Date?
    var attendees: [String]    // UIDs
    var reminderDays: [Int]

    enum EventType: String, Codable, CaseIterable {
        case competition     = "Competition"
        case meeting         = "Meeting"
        case workshop        = "Workshop"
        case conference      = "Conference"
        case fundraiser      = "Fundraiser"
        case socialEvent     = "Social"
        case deadline        = "Deadline"

        var color: Color {
            switch self {
            case .competition:  return FBLAColors.goldAccent
            case .meeting:      return FBLAColors.navyBlue
            case .workshop:     return FBLAColors.lightNavy
            case .conference:   return FBLAColors.deepNavy
            case .fundraiser:   return FBLAColors.successGreen
            case .socialEvent:  return Color(red: 0.55, green: 0.27, blue: 0.87)
            case .deadline:     return FBLAColors.errorRed
            }
        }
        var icon: String {
            switch self {
            case .competition:  return "trophy.fill"
            case .meeting:      return "person.3.fill"
            case .workshop:     return "hammer.fill"
            case .conference:   return "building.columns.fill"
            case .fundraiser:   return "dollarsign.circle.fill"
            case .socialEvent:  return "star.fill"
            case .deadline:     return "exclamationmark.circle.fill"
            }
        }
    }

    var isUpcoming: Bool { startDate > Date() }
    var daysUntil: Int { Calendar.current.dateComponents([.day], from: Date(), to: startDate).day ?? 0 }
    var isToday: Bool { Calendar.current.isDateInToday(startDate) }
    var isThisWeek: Bool { daysUntil >= 0 && daysUntil <= 7 }

    var formattedDate: String {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f.string(from: startDate)
    }

    // Sample data
    static let samples: [FBLAEvent] = [
        FBLAEvent(id: "e1", title: "Chapter Meeting", description: "Monthly chapter meeting to discuss upcoming events and officer reports.", type: .meeting, startDate: Date().addingTimeInterval(86400 * 2), endDate: Date().addingTimeInterval(86400 * 2 + 3600), location: "Room 204", isVirtual: false, registrationURL: "", registrationDeadline: nil, attendees: [], reminderDays: [1]),
        FBLAEvent(id: "e2", title: "State Leadership Conference", description: "Annual SLC featuring over 60 competitive events. Members compete for top honors to advance to NLC.", type: .conference, startDate: Date().addingTimeInterval(86400 * 30), endDate: Date().addingTimeInterval(86400 * 33), location: "State Convention Center", isVirtual: false, registrationURL: "https://fbla.org", registrationDeadline: Date().addingTimeInterval(86400 * 14), attendees: [], reminderDays: [7, 1]),
        FBLAEvent(id: "e3", title: "Business Plan Competition", description: "Present your business plan to a panel of local business leaders.", type: .competition, startDate: Date().addingTimeInterval(86400 * 10), endDate: Date().addingTimeInterval(86400 * 10 + 7200), location: "Virtual", isVirtual: true, registrationURL: "", registrationDeadline: Date().addingTimeInterval(86400 * 5), attendees: [], reminderDays: [7, 1]),
        FBLAEvent(id: "e4", title: "Registration Deadline – SLC", description: "Last day to register for State Leadership Conference competitive events.", type: .deadline, startDate: Date().addingTimeInterval(86400 * 7), endDate: Date().addingTimeInterval(86400 * 7), location: "Online", isVirtual: true, registrationURL: "https://fbla.org/register", registrationDeadline: nil, attendees: [], reminderDays: [3, 1])
    ]
}

// MARK: Resource / Document

struct FBLAResource: Identifiable, Codable {
    @DocumentID var id: String?
    var title: String
    var description: String
    var category: ResourceCategory
    var fileURL: String
    var fileType: FileType
    var uploadedBy: String
    var uploadedByUID: String
    var uploadedAt: Date
    var isOfficialFBLA: Bool
    var downloadCount: Int
    var tags: [String]

    enum ResourceCategory: String, Codable, CaseIterable {
        case competitive  = "Competitive Events"
        case officer      = "Officer Resources"
        case membership   = "Membership"
        case national     = "National Programs"
        case forms        = "Forms & Applications"
        case general      = "General"

        var icon: String {
            switch self {
            case .competitive: return "trophy.fill"
            case .officer:     return "star.fill"
            case .membership:  return "person.badge.plus"
            case .national:    return "flag.fill"
            case .forms:       return "doc.fill"
            case .general:     return "folder.fill"
            }
        }
        var color: Color {
            switch self {
            case .competitive: return FBLAColors.goldAccent
            case .officer:     return FBLAColors.navyBlue
            case .membership:  return FBLAColors.lightNavy
            case .national:    return FBLAColors.deepNavy
            case .forms:       return FBLAColors.successGreen
            case .general:     return FBLAColors.subtleGray
            }
        }
    }

    enum FileType: String, Codable, CaseIterable {
        case pdf  = "PDF"
        case doc  = "DOC"
        case link = "Link"
        case xlsx = "Excel"
        case ppt  = "PPT"

        var icon: String {
            switch self {
            case .pdf:  return "doc.richtext.fill"
            case .doc:  return "doc.fill"
            case .link: return "link.circle.fill"
            case .xlsx: return "tablecells.fill"
            case .ppt:  return "rectangle.stack.fill"
            }
        }
        var color: Color {
            switch self {
            case .pdf:  return FBLAColors.errorRed
            case .doc:  return FBLAColors.lightNavy
            case .link: return FBLAColors.goldAccent
            case .xlsx: return FBLAColors.successGreen
            case .ppt:  return FBLAColors.warningOrange
            }
        }
    }

    var formattedDate: String {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f.string(from: uploadedAt)
    }

    static let samples: [FBLAResource] = [
        FBLAResource(id: "r1", title: "Competitive Events Handbook 2024-25", description: "Complete guidelines for all FBLA competitive events including topic areas, event formats, and scoring rubrics.", category: .competitive, fileURL: "https://fbla.org", fileType: .pdf, uploadedBy: "National FBLA", uploadedByUID: "national", uploadedAt: Date().addingTimeInterval(-86400 * 5), isOfficialFBLA: true, downloadCount: 145, tags: ["Competition", "Events", "Handbook"]),
        FBLAResource(id: "r2", title: "Chapter Officer Duties Guide", description: "Detailed guide outlining the responsibilities of each chapter officer position.", category: .officer, fileURL: "https://fbla.org", fileType: .pdf, uploadedBy: "Adviser", uploadedByUID: "adviser1", uploadedAt: Date().addingTimeInterval(-86400 * 10), isOfficialFBLA: false, downloadCount: 32, tags: ["Officers", "Duties"]),
        FBLAResource(id: "r3", title: "State Conference Registration Link", description: "Official link to register for the State Leadership Conference.", category: .national, fileURL: "https://fbla.org/slc", fileType: .link, uploadedBy: "Adviser", uploadedByUID: "adviser1", uploadedAt: Date().addingTimeInterval(-86400 * 2), isOfficialFBLA: true, downloadCount: 89, tags: ["SLC", "Registration"])
    ]
}

// MARK: Question of the Day

struct QuestionOfDay: Identifiable, Codable {
    @DocumentID var id: String?
    var question: String
    var options: [String]          // A, B, C, D
    var correctIndex: Int
    var explanation: String
    var category: String
    var difficulty: Difficulty
    var date: Date
    var responses: [String: Int]   // uid -> answer index

    enum Difficulty: String, Codable {
        case easy   = "Easy"
        case medium = "Medium"
        case hard   = "Hard"

        var color: Color {
            switch self {
            case .easy:   return FBLAColors.successGreen
            case .medium: return FBLAColors.goldAccent
            case .hard:   return FBLAColors.errorRed
            }
        }
    }

    var totalResponses: Int { responses.count }
    var correctResponses: Int { responses.values.filter { $0 == correctIndex }.count }
    var accuracy: Double {
        guard totalResponses > 0 else { return 0 }
        return Double(correctResponses) / Double(totalResponses)
    }
    var responseDistribution: [Double] {
        guard totalResponses > 0 else { return [0, 0, 0, 0] }
        return (0..<4).map { i in
            Double(responses.values.filter { $0 == i }.count) / Double(totalResponses)
        }
    }

    static let sample = QuestionOfDay(
        id: "q1",
        question: "Which of the following best describes the concept of 'opportunity cost' in economics?",
        options: [
            "The monetary cost of purchasing a good",
            "The value of the next-best alternative forgone when making a decision",
            "The total cost of production including all inputs",
            "The cost of missed business opportunities due to market competition"
        ],
        correctIndex: 1,
        explanation: "Opportunity cost represents the value of what you give up when choosing one option over another. It's a fundamental economic concept that helps in decision-making.",
        category: "Economics",
        difficulty: .medium,
        date: Date(),
        responses: ["user1": 1, "user2": 0, "user3": 1, "user4": 2, "user5": 1, "user6": 1, "user7": 3, "user8": 1]
    )
}

// MARK: Award

struct FBLAAward: Identifiable, Codable {
    let id: String
    var name: String
    var level: AwardLevel
    var event: String
    var year: Int
    var place: Int?   // 1, 2, 3 or nil
    var description: String

    enum AwardLevel: String, Codable {
        case chapter  = "Chapter"
        case district = "District"
        case state    = "State"
        case national = "National"

        var color: Color {
            switch self {
            case .chapter:  return FBLAColors.subtleGray
            case .district: return FBLAColors.successGreen
            case .state:    return FBLAColors.goldAccent
            case .national: return FBLAColors.goldDark
            }
        }
        var badge: String {
            switch self {
            case .chapter:  return "C"
            case .district: return "D"
            case .state:    return "S"
            case .national: return "N"
            }
        }
    }

    var placeText: String? {
        guard let p = place else { return nil }
        switch p {
        case 1: return "1st Place"
        case 2: return "2nd Place"
        case 3: return "3rd Place"
        default: return "Top \(p)"
        }
    }
}
