//
//  MainTab.swift
//  FBLA
//
//  Created by Geonhee Shin on 3/12/26.
//

import SwiftUI
import Combine
import FirebaseFirestore

struct NewsView: View {
    @StateObject private var viewModel = NewsViewModel()
    @State private var selectedCategory: NewsArticle.NewsCategory? = nil
    @State private var searchText = ""

    private var filteredArticles: [NewsArticle] {
        var articles = viewModel.articles
        if let cat = selectedCategory {
            articles = articles.filter { $0.category == cat }
        }
        if !searchText.isEmpty {
            articles = articles.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.body.localizedCaseInsensitiveContains(searchText)
            }
        }
        return articles
    }

    var body: some View {
        NavigationStack {
            ZStack {
                FBLAColors.creamBg.ignoresSafeArea()

                VStack(spacing: 0) {
                    newsHeader

                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 16) {
                            socialMediaStrip
                                .padding(.horizontal, 16)
                                .padding(.top, 14)
                            
                            SocialHighlightsView()
                                .padding(.horizontal, 16)

                            categoryFilter
                                .padding(.horizontal, 16)

                            if selectedCategory == nil && searchText.isEmpty,
                               let featured = viewModel.articles.first(where: { $0.isFeatured }) {
                                NavigationLink(destination: ArticleDetailView(article: featured)) {
                                    FeaturedArticleCard(article: featured)
                                }
                                .buttonStyle(PlainButtonStyle())
                                .padding(.horizontal, 16)
                            }

                            if filteredArticles.isEmpty {
                                EmptyStateView(icon: "newspaper", message: "No articles found")
                                    .padding(.top, 40)
                            } else {
                                VStack(spacing: 12) {
                                    ForEach(filteredArticles) { article in
                                        NavigationLink(destination: ArticleDetailView(article: article)) {
                                            ArticleCard(article: article)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                                .padding(.horizontal, 16)
                            }

                            Spacer(minLength: 100)
                        }
                    }
                    .refreshable { await viewModel.refreshAsync() }
                }
            }
            .ignoresSafeArea(edges: .top)
            .navigationBarHidden(true)
            .onAppear { viewModel.loadArticles() }
        }
    }

    // MARK: Header

    private var newsHeader: some View {
        VStack(spacing: 0) {
            GeometryReader { geo in
                ZStack(alignment: .bottom) {
                    FBLAColors.navyBlue
                        .frame(height: geo.size.height + geo.safeAreaInsets.top)
                        .offset(y: -geo.safeAreaInsets.top)

                    HStack {
                        VStack(alignment: .leading, spacing: 1) {
                            Text("News & Updates")
                                .font(FBLAFonts.display(20))
                                .foregroundColor(.white)
                            Text("Stay connected with FBLA")
                                .font(FBLAFonts.body(12))
                                .foregroundColor(.white.opacity(0.55))
                        }
                        Spacer()
                        Image(systemName: "newspaper.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(FBLAColors.goldGradient)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 14)
                }
            }
            .frame(height: 110)

            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(FBLAColors.navyBlue.opacity(0.4))
                TextField("Search news...", text: $searchText)
                    .font(FBLAFonts.body(14))
                    .foregroundColor(FBLAColors.navyBlue)
                if !searchText.isEmpty {
                    Button { searchText = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(FBLAColors.navyBlue.opacity(0.3))
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .shadow(color: FBLAColors.navyBlue.opacity(0.08), radius: 6, x: 0, y: 2)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(FBLAColors.navyBlue)
        }
    }

    // MARK: Social Media Strip

    private var socialMediaStrip: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Chapter Social Media")
                .font(FBLAFonts.bodyBold(15))
                .foregroundColor(FBLAColors.navyBlue)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.socialLinks) { link in
                        SocialMediaButton(link: link)
                    }
                }
            }
            NavigationLink(destination: SocialHighlightsView()) {
                                HStack(spacing: 8) {
                                    Image(systemName: "photo.on.rectangle.angled")
                                        .font(.system(size: 14))
                                        .foregroundColor(.white)
                                        .frame(width: 28, height: 28)
                                        .background(FBLAColors.navyBlue)
                                        .clipShape(Circle())
                                    
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text("Highlights")
                                            .font(FBLAFonts.bodyMedium(12))
                                            .foregroundColor(FBLAColors.navyBlue)
                                        Text("Chapter posts")
                                            .font(FBLAFonts.caption(11))
                                            .foregroundColor(FBLAColors.navyBlue.opacity(0.5))
                                    }
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .shadow(color: FBLAColors.navyBlue.opacity(0.07), radius: 6, x: 0, y: 2)
                            }
        }
    }

    // MARK: Category Filter

    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                // All
                CategoryChip(
                    label: "All",
                    icon: "rectangle.grid.2x2.fill",
                    isSelected: selectedCategory == nil,
                    color: FBLAColors.navyBlue
                ) { withAnimation { selectedCategory = nil } }

                ForEach(NewsArticle.NewsCategory.allCases, id: \.self) { cat in
                    CategoryChip(
                        label: cat.rawValue,
                        icon: cat.icon,
                        isSelected: selectedCategory == cat,
                        color: cat.color
                    ) { withAnimation { selectedCategory = cat } }
                }
            }
        }
    }
}

// MARK: Featured Article Card

struct FeaturedArticleCard: View {
    let article: NewsArticle

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .bottomLeading) {
                Rectangle()
                    .fill(LinearGradient(
                        colors: [article.category.color, article.category.color.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(height: 160)

                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Image(systemName: article.category.icon)
                            .font(.system(size: 80))
                            .foregroundColor(.white.opacity(0.08))
                            .rotationEffect(.degrees(-15))
                    }
                }
                .frame(height: 160)

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("FEATURED")
                            .font(FBLAFonts.caption(10))
                            .foregroundColor(.white)
                            .kerning(2)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(FBLAColors.goldAccent)
                            .clipShape(Capsule())

                        Spacer()

                        Image(systemName: article.category.icon)
                            .font(.system(size: 16))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 14)

                    Spacer()

                    VStack(alignment: .leading, spacing: 4) {
                        Text(article.category.rawValue.uppercased())
                            .font(FBLAFonts.caption(11))
                            .foregroundColor(.white.opacity(0.7))
                            .kerning(1.5)

                        Text(article.title)
                            .font(FBLAFonts.display(19))
                            .foregroundColor(.white)
                            .lineLimit(2)
                    }
                    .padding(16)
                }
                .frame(height: 160)
            }

            // Footer
            HStack(spacing: 12) {
                Circle()
                    .fill(FBLAColors.goldGradient)
                    .frame(width: 32, height: 32)
                    .overlay(
                        Text(String(article.authorName.prefix(1)))
                            .font(FBLAFonts.bodyBold(13))
                            .foregroundColor(FBLAColors.navyBlue)
                    )

                VStack(alignment: .leading, spacing: 1) {
                    Text(article.authorName)
                        .font(FBLAFonts.bodyMedium(13))
                        .foregroundColor(FBLAColors.navyBlue)
                    Text(article.timeAgo)
                        .font(FBLAFonts.caption(12))
                        .foregroundColor(FBLAColors.navyBlue.opacity(0.5))
                }

                Spacer()

                HStack(spacing: 4) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 12))
                        .foregroundColor(FBLAColors.errorRed.opacity(0.7))
                    Text("\(article.likes)")
                        .font(FBLAFonts.caption(13))
                        .foregroundColor(FBLAColors.navyBlue.opacity(0.6))
                }
            }
            .padding(16)
            .background(Color.white)
        }
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: FBLAColors.navyBlue.opacity(0.1), radius: 16, x: 0, y: 6)
    }
}

// MARK: Article Card

struct ArticleCard: View {
    let article: NewsArticle

    var body: some View {
        HStack(spacing: 14) {
            // Category icon
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(article.category.color.opacity(0.12))
                    .frame(width: 54, height: 54)
                Image(systemName: article.category.icon)
                    .font(.system(size: 20))
                    .foregroundColor(article.category.color)
            }

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Text(article.category.rawValue)
                        .font(FBLAFonts.caption(11))
                        .foregroundColor(article.category.color)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(article.category.color.opacity(0.1))
                        .clipShape(Capsule())

                    if let platform = article.socialPlatform {
                        Image(systemName: platform.icon)
                            .font(.system(size: 11))
                            .foregroundColor(platform.color)
                    }

                    Spacer()

                    Text(article.timeAgo)
                        .font(FBLAFonts.caption(11))
                        .foregroundColor(FBLAColors.navyBlue.opacity(0.4))
                }

                Text(article.title)
                    .font(FBLAFonts.bodyMedium(14))
                    .foregroundColor(FBLAColors.navyBlue)
                    .lineLimit(2)

                HStack(spacing: 6) {
                    Text(article.authorName)
                        .font(FBLAFonts.caption(12))
                        .foregroundColor(FBLAColors.navyBlue.opacity(0.5))

                    Spacer()

                    Image(systemName: "heart")
                        .font(.system(size: 11))
                        .foregroundColor(FBLAColors.navyBlue.opacity(0.4))
                    Text("\(article.likes)")
                        .font(FBLAFonts.caption(12))
                        .foregroundColor(FBLAColors.navyBlue.opacity(0.4))
                }
            }
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: FBLAColors.navyBlue.opacity(0.06), radius: 8, x: 0, y: 3)
    }
}

// MARK: Article Detail

struct ArticleDetailView: View {
    let article: NewsArticle
    @State private var liked = false
    @State private var likeCount: Int

    init(article: NewsArticle) {
        self.article = article
        _likeCount = State(initialValue: article.likes)
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                ZStack(alignment: .bottomLeading) {
                    Rectangle()
                        .fill(LinearGradient(
                            colors: [article.category.color, article.category.color.opacity(0.5)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .frame(height: 220)

                    HStack {
                        Spacer()
                        Image(systemName: article.category.icon)
                            .font(.system(size: 100))
                            .foregroundColor(.white.opacity(0.07))
                            .padding(.trailing, -20)
                    }
                    .frame(height: 220)

                    VStack(alignment: .leading, spacing: 6) {
                        Spacer()
                        Text(article.category.rawValue.uppercased())
                            .font(FBLAFonts.caption(11))
                            .foregroundColor(.white.opacity(0.7))
                            .kerning(2)
                        Text(article.title)
                            .font(FBLAFonts.display(22))
                            .foregroundColor(.white)
                    }
                    .padding(20)
                    .frame(height: 220)
                }

                // Content
                VStack(alignment: .leading, spacing: 20) {
                    // Meta
                    HStack(spacing: 14) {
                        Circle()
                            .fill(FBLAColors.goldGradient)
                            .frame(width: 40, height: 40)
                            .overlay(
                                Text(String(article.authorName.prefix(1)))
                                    .font(FBLAFonts.bodyBold(15))
                                    .foregroundColor(FBLAColors.navyBlue)
                            )

                        VStack(alignment: .leading, spacing: 2) {
                            Text(article.authorName)
                                .font(FBLAFonts.bodyMedium(14))
                                .foregroundColor(FBLAColors.navyBlue)
                            HStack(spacing: 4) {
                                FBLARoleBadge(role: article.authorRole)
                                Text("• \(article.timeAgo)")
                                    .font(FBLAFonts.caption(12))
                                    .foregroundColor(FBLAColors.navyBlue.opacity(0.4))
                            }
                        }

                        Spacer()

                        // Like button
                        Button {
                            FBLAHaptics.impact(.light)
                            liked.toggle()
                            likeCount += liked ? 1 : -1
                        } label: {
                            VStack(spacing: 3) {
                                Image(systemName: liked ? "heart.fill" : "heart")
                                    .font(.system(size: 20))
                                    .foregroundColor(liked ? FBLAColors.errorRed : FBLAColors.navyBlue.opacity(0.4))
                                    .scaleEffect(liked ? 1.15 : 1.0)
                                    .animation(.spring(response: 0.3, dampingFraction: 0.5), value: liked)
                                Text("\(likeCount)")
                                    .font(FBLAFonts.caption(12))
                                    .foregroundColor(FBLAColors.navyBlue.opacity(0.5))
                            }
                        }
                    }

                    Divider()

                    // Body text
                    Text(article.body)
                        .font(FBLAFonts.serif(16))
                        .foregroundColor(FBLAColors.navyBlue.opacity(0.85))
                        .lineSpacing(6)

                    // Social CTA
                    if let platform = article.socialPlatform, let url = article.socialURL {
                        Link(destination: URL(string: url)!) {
                            HStack(spacing: 10) {
                                Image(systemName: platform.icon)
                                    .font(.system(size: 16))
                                Text("View on \(platform.rawValue)")
                                    .font(FBLAFonts.bodyMedium(15))
                                Spacer()
                                Image(systemName: "arrow.up.right")
                                    .font(.system(size: 14))
                            }
                            .foregroundColor(.white)
                            .padding(16)
                            .background(platform.color)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                    }

                    // Tags
                    if !article.tags.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Tags")
                                .font(FBLAFonts.bodyMedium(13))
                                .foregroundColor(FBLAColors.navyBlue.opacity(0.5))

                            FlowLayout(items: article.tags) { tag in
                                Text("#\(tag)")
                                    .font(FBLAFonts.caption(13))
                                    .foregroundColor(FBLAColors.navyBlue)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(FBLAColors.navyBlue.opacity(0.07))
                                    .clipShape(Capsule())
                            }
                        }
                    }

                    Spacer(minLength: 60)
                }
                .padding(20)
                .background(Color.white)
            }
        }
        .ignoresSafeArea(edges: .top)
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("")
    }
}

// MARK: Social Media Button

struct SocialLink: Identifiable {
    let id = UUID()
    let platform: NewsArticle.SocialPlatform
    let handle: String
    let url: String
}

struct SocialMediaButton: View {
    let link: SocialLink

    var body: some View {
        Link(destination: URL(string: link.url)!) {
            HStack(spacing: 8) {
                Image(systemName: link.platform.icon)
                    .font(.system(size: 14))
                    .foregroundColor(.white)
                    .frame(width: 28, height: 28)
                    .background(link.platform.color)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 1) {
                    Text(link.platform.rawValue)
                        .font(FBLAFonts.bodyMedium(12))
                        .foregroundColor(FBLAColors.navyBlue)
                    Text(link.handle)
                        .font(FBLAFonts.caption(11))
                        .foregroundColor(FBLAColors.navyBlue.opacity(0.5))
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .shadow(color: FBLAColors.navyBlue.opacity(0.07), radius: 6, x: 0, y: 2)
        }
    }
}

// MARK: Category Chip

struct CategoryChip: View {
    let label: String
    let icon: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 11))
                Text(label)
                    .font(FBLAFonts.body(13))
            }
            .foregroundColor(isSelected ? .white : FBLAColors.navyBlue)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(isSelected ? color : Color.white)
            .clipShape(Capsule())
            .shadow(color: isSelected ? color.opacity(0.3) : FBLAColors.navyBlue.opacity(0.06), radius: 4, x: 0, y: 2)
        }
        .animation(.spring(response: 0.3), value: isSelected)
    }
}

// MARK: Flow Layout

struct FlowLayout<Item: Hashable, Content: View>: View {
    let items: [Item]
    @ViewBuilder let content: (Item) -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                ForEach(items, id: \.self) { item in
                    content(item)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: Empty State

struct EmptyStateView: View {
    let icon: String
    let message: String

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 44))
                .foregroundColor(FBLAColors.navyBlue.opacity(0.2))
            Text(message)
                .font(FBLAFonts.body(16))
                .foregroundColor(FBLAColors.navyBlue.opacity(0.4))
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: News ViewModel

class NewsViewModel: ObservableObject {
    @Published var articles: [NewsArticle] = []
    @Published var isLoading = true

    let socialLinks: [SocialLink] = [
        SocialLink(platform: .instagram, handle: "@FBLANational", url: "https://instagram.com/fbla_national"),
        SocialLink(platform: .twitter, handle: "@FBLA_NLC", url: "https://twitter.com/fbla_nlc"),
        SocialLink(platform: .facebook, handle: "FBLA", url: "https://facebook.com/fbla"),
        SocialLink(platform: .youtube, handle: "FBLA Channel", url: "https://youtube.com/fbla"),
        SocialLink(platform: .linkedin, handle: "FBLA-PBL", url: "https://linkedin.com/company/fbla-pbl")
    ]

    private let db = Firestore.firestore()

    func loadArticles() {
        db.collection("news")
            .order(by: "publishedAt", descending: true)
            .limit(to: 30)
            .addSnapshotListener { [weak self] snapshot, _ in
                guard let self = self else { return }
                DispatchQueue.main.async {
                    self.isLoading = false
                    if let docs = snapshot?.documents, !docs.isEmpty {
                        self.articles = docs.compactMap { try? $0.data(as: NewsArticle.self) }
                    } else {
                        self.articles = NewsArticle.samples
                    }
                }
            }
    }

    func refreshAsync() async {
        return await withCheckedContinuation { continuation in
            db.collection("news")
                .order(by: "publishedAt", descending: true)
                .limit(to: 30)
                .getDocuments { [weak self] snapshot, _ in
                    guard let self = self else { continuation.resume(); return }
                    DispatchQueue.main.async {
                        if let docs = snapshot?.documents, !docs.isEmpty {
                            self.articles = docs.compactMap { try? $0.data(as: NewsArticle.self) }
                        }
                        continuation.resume()
                    }
                }
        }
    }
}
