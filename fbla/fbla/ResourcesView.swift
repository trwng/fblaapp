//
//  ResourcesView.swift
//  FBLA
//
//  Created by Geonhee Shin on 3/08/26.
//


import SwiftUI
import Combine
import FirebaseFirestore

struct ResourcesView: View {
    @StateObject private var viewModel = ResourcesViewModel()
    @State private var selectedCategory: FBLAResource.ResourceCategory? = nil
    @State private var searchText = ""
    @State private var showAddResource = false

    private var filteredResources: [FBLAResource] {
        var res = viewModel.resources
        if let cat = selectedCategory { res = res.filter { $0.category == cat } }
        if !searchText.isEmpty {
            res = res.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.description.localizedCaseInsensitiveContains(searchText) ||
                $0.tags.contains(where: { $0.localizedCaseInsensitiveContains(searchText) })
            }
        }
        return res
    }

    var body: some View {
        NavigationStack {
            ZStack {
                FBLAColors.creamBg.ignoresSafeArea()

                VStack(spacing: 0) {
                    resourcesHeader

                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 16) {
                            categoryFilter
                                .padding(.horizontal, 16)
                                .padding(.top, 14)

                            statsRow
                                .padding(.horizontal, 16)

                            if filteredResources.isEmpty {
                                EmptyStateView(icon: "folder", message: "No resources found")
                                    .padding(.top, 40)
                            } else {
                                LazyVStack(spacing: 12) {
                                    ForEach(filteredResources) { resource in
                                        ResourceCard(resource: resource)
                                            .onTapGesture {
                                                FBLAHaptics.impact(.light)
                                                openResource(resource)
                                            }
                                    }
                                }
                                .padding(.horizontal, 16)
                            }

                            Spacer(minLength: 100)
                        }
                    }
                    .refreshable { viewModel.loadResources() }
                }
            }
            .ignoresSafeArea(edges: .top)
            .navigationBarHidden(true)
            .onAppear { viewModel.loadResources() }
            .sheet(isPresented: $showAddResource) {
                AddResourceSheet { resource in viewModel.addResource(resource) }
            }
        }
    }

    // MARK: Header

    private var resourcesHeader: some View {
        VStack(spacing: 0) {
            GeometryReader { geo in
                ZStack(alignment: .bottom) {
                    FBLAColors.navyBlue
                        .frame(height: geo.size.height + geo.safeAreaInsets.top)
                        .offset(y: -geo.safeAreaInsets.top)

                    HStack {
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Resources")
                                .font(FBLAFonts.display(20))
                                .foregroundColor(.white)
                            Text("Documents, guides & links")
                                .font(FBLAFonts.body(12))
                                .foregroundColor(.white.opacity(0.55))
                        }
                        Spacer()
                        Button {
                            FBLAHaptics.impact(.medium)
                            showAddResource = true
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "plus")
                                Text("Add")
                            }
                            .font(FBLAFonts.bodyMedium(13))
                            .foregroundColor(FBLAColors.navyBlue)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(FBLAColors.goldGradient)
                            .clipShape(Capsule())
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 14)
                }
            }
            .frame(height: 110)

            // Search bar
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(FBLAColors.navyBlue.opacity(0.4))
                TextField("Search resources...", text: $searchText)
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

    // MARK: Category Filter

    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                CategoryChip(
                    label: "All",
                    icon: "folder.fill",
                    isSelected: selectedCategory == nil,
                    color: FBLAColors.navyBlue
                ) { withAnimation { selectedCategory = nil } }

                ForEach(FBLAResource.ResourceCategory.allCases, id: \.self) { cat in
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

    // MARK: Stats Row

    private var statsRow: some View {
        HStack(spacing: 12) {
            miniStat(value: "\(viewModel.resources.count)", label: "Total", color: FBLAColors.navyBlue)
            miniStat(value: "\(viewModel.resources.filter { $0.isOfficialFBLA }.count)", label: "Official", color: FBLAColors.goldAccent)
            miniStat(value: "\(viewModel.resources.reduce(0) { $0 + $1.downloadCount })", label: "Downloads", color: FBLAColors.successGreen)
        }
    }

    private func miniStat(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(FBLAFonts.display(20))
                .foregroundColor(color)
            Text(label)
                .font(FBLAFonts.caption(11))
                .foregroundColor(FBLAColors.navyBlue.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: FBLAColors.navyBlue.opacity(0.05), radius: 6)
    }

    private func openResource(_ resource: FBLAResource) {
        guard resource.fileType == .link || resource.fileType == .pdf || !resource.fileURL.isEmpty,
              let url = URL(string: resource.fileURL) else { return }
        UIApplication.shared.open(url)
        // Increment download count
        viewModel.incrementDownload(resourceID: resource.id ?? "")
    }
}

// MARK: Resource Card

struct ResourceCard: View {
    let resource: FBLAResource

    var body: some View {
        HStack(spacing: 14) {
            // File type icon
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(resource.fileType.color.opacity(0.12))
                    .frame(width: 56, height: 56)

                Image(systemName: resource.fileType.icon)
                    .font(.system(size: 22))
                    .foregroundColor(resource.fileType.color)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    if resource.isOfficialFBLA {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 12))
                            .foregroundColor(FBLAColors.goldAccent)
                    }

                    Text(resource.category.rawValue)
                        .font(FBLAFonts.caption(11))
                        .foregroundColor(resource.category.color)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(resource.category.color.opacity(0.1))
                        .clipShape(Capsule())

                    Spacer()

                    Text(resource.fileType.rawValue)
                        .font(FBLAFonts.caption(11))
                        .foregroundColor(resource.fileType.color)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(resource.fileType.color.opacity(0.1))
                        .clipShape(Capsule())
                }

                Text(resource.title)
                    .font(FBLAFonts.bodyMedium(14))
                    .foregroundColor(FBLAColors.navyBlue)
                    .lineLimit(2)

                HStack(spacing: 8) {
                    Image(systemName: "arrow.down.circle")
                        .font(.system(size: 11))
                    Text("\(resource.downloadCount)")
                        .font(FBLAFonts.caption(12))

                    Text("•")

                    Text("By \(resource.uploadedBy)")
                        .font(FBLAFonts.caption(12))
                        .lineLimit(1)
                }
                .foregroundColor(FBLAColors.navyBlue.opacity(0.45))
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundColor(FBLAColors.navyBlue.opacity(0.25))
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: FBLAColors.navyBlue.opacity(0.06), radius: 8, x: 0, y: 3)
    }
}

// MARK: Add Resource Sheet

struct AddResourceSheet: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authManager: AuthManager
    let onAdd: (FBLAResource) -> Void

    @State private var title = ""
    @State private var description = ""
    @State private var category: FBLAResource.ResourceCategory = .general
    @State private var fileURL = ""
    @State private var fileType: FBLAResource.FileType = .link
    @State private var tags = ""
    @State private var isSaving = false

    private var isValid: Bool {
        !title.isEmpty && !fileURL.isEmpty && (fileType != .link || fileURL.hasPrefix("http"))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Resource Details") {
                    TextField("Title", text: $title)

                    ZStack(alignment: .topLeading) {
                        if description.isEmpty {
                            Text("Description (optional)")
                                .foregroundColor(Color(.placeholderText))
                                .padding(.top, 8)
                                .padding(.leading, 4)
                        }
                        TextEditor(text: $description)
                            .frame(minHeight: 80)
                    }

                    Picker("Category", selection: $category) {
                        ForEach(FBLAResource.ResourceCategory.allCases, id: \.self) { c in
                            Label(c.rawValue, systemImage: c.icon).tag(c)
                        }
                    }

                    Picker("File Type", selection: $fileType) {
                        let types: [FBLAResource.FileType] = [.pdf, .doc, .link, .xlsx, .ppt]
                        ForEach(types, id: \.self) { f in
                            Text(f.rawValue).tag(f)
                        }
                    }
                }

                Section("Access") {
                    TextField(fileType == .link ? "https://..." : "File URL or Drive Link", text: $fileURL)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    if fileType == .link && !fileURL.isEmpty && !fileURL.hasPrefix("http") {
                        Label("URL must start with http:// or https://", systemImage: "exclamationmark.circle")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }

                Section("Tags (comma separated)") {
                    TextField("e.g. Competition, Handbook, 2024", text: $tags)
                }
            }
            .navigationTitle("Add Resource")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(FBLAColors.navyBlue.opacity(0.6))
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        guard isValid, let user = authManager.currentUser else { return }
                        isSaving = true
                        let tagList = tags.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
                        let resource = FBLAResource(
                            id: UUID().uuidString,
                            title: title,
                            description: description,
                            category: category,
                            fileURL: fileURL,
                            fileType: fileType,
                            uploadedBy: user.name,
                            uploadedByUID: user.uid,
                            uploadedAt: Date(),
                            isOfficialFBLA: user.role.lowercased() == "adviser",
                            downloadCount: 0,
                            tags: tagList
                        )
                        FBLAHaptics.success()
                        onAdd(resource)
                        dismiss()
                    } label: {
                        if isSaving { ProgressView().scaleEffect(0.8) }
                        else { Text("Add").fontWeight(.semibold) }
                    }
                    .foregroundColor(isValid ? FBLAColors.goldAccent : .gray)
                    .disabled(!isValid || isSaving)
                }
            }
        }
    }
}

// MARK: Resources ViewModel

class ResourcesViewModel: ObservableObject {
    @Published var resources: [FBLAResource] = []
    @Published var isLoading = false

    private let db = Firestore.firestore()

    func loadResources() {
        isLoading = true
        db.collection("resources")
            .order(by: "uploadedAt", descending: true)
            .addSnapshotListener { [weak self] snapshot, _ in
                guard let self = self else { return }
                DispatchQueue.main.async {
                    self.isLoading = false
                    if let docs = snapshot?.documents, !docs.isEmpty {
                        self.resources = docs.compactMap { try? $0.data(as: FBLAResource.self) }
                    } else {
                        self.resources = FBLAResource.samples
                    }
                }
            }
    }

    func addResource(_ resource: FBLAResource) {
        guard let encoded = try? Firestore.Encoder().encode(resource) else { return }
        db.collection("resources").addDocument(data: encoded)
    }

    func incrementDownload(resourceID: String) {
        db.collection("resources").document(resourceID)
            .updateData(["downloadCount": FieldValue.increment(Int64(1))])
        if let idx = resources.firstIndex(where: { $0.id == resourceID }) {
            resources[idx].downloadCount += 1
        }
    }
}
