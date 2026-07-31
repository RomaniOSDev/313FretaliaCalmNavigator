import SwiftUI

struct MosaicListView: View {
    @EnvironmentObject var store: AppDataStore
    @State private var showEditor = false
    @State private var editingEntry: MemoryEntry?
    @State private var showCollections = false
    @State private var showCompare = false
    @State private var showCompareNeedAlert = false
    @State private var searchText = ""
    @State private var selectedMood: MoodTag?
    @State private var showArchived = false
    @State private var pinnedOnly = false
    @State private var sortOption: MosaicSortOption = .newest
    @State private var recallEntry: MemoryEntry?
    @State private var showRecallNeedAlert = false

    private var filtered: [MemoryEntry] {
        store.filteredEntries(
            search: searchText,
            mood: selectedMood,
            showArchived: showArchived,
            favouritesOnly: pinnedOnly,
            sort: sortOption
        )
    }

    var body: some View {
        NavigationStack {
            ScreenBackground {
                ScrollView {
                    VStack(spacing: 16) {
                        bannerSection

                        createCollageButton

                        if !store.entries.isEmpty {
                            ReflectionEditorCard()
                            controlsSection
                        }

                        if store.entries.isEmpty {
                            emptyState
                        } else if filtered.isEmpty {
                            filteredEmptyState
                        } else {
                            entriesList
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 120)
                }
            }
            .navigationTitle("Mosaic")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        FeedbackHelper.tap()
                        openRecall()
                    } label: {
                        Image(systemName: "sparkles")
                            .foregroundStyle(Color("AppPrimary"))
                    }
                    .accessibilityLabel("Random Recall")
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        FeedbackHelper.tap()
                        openCompare()
                    } label: {
                        Image(systemName: "rectangle.split.2x1")
                            .foregroundStyle(Color("AppPrimary"))
                    }
                    .accessibilityLabel("Compare")
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        FeedbackHelper.tap()
                        showCollections = true
                    } label: {
                        Image(systemName: "heart.text.square.fill")
                            .foregroundStyle(Color("AppPrimary"))
                    }
                    .accessibilityLabel("Collections")
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        openNewCollage()
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(Color("AppPrimary"))
                    }
                    .accessibilityLabel("New Collage")
                }
            }
            .overlay(alignment: .bottomTrailing) {
                FloatingActionButton {
                    openNewCollage()
                }
                .padding(.trailing, 20)
                .padding(.bottom, 12)
                .accessibilityLabel("New Collage")
            }
            .alert("Need Two Collages", isPresented: $showCompareNeedAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Create at least two collages to compare them side by side.")
            }
            .alert("Nothing to Recall", isPresented: $showRecallNeedAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Create a collage first. If everything is archived, turn on Archived filter.")
            }
            .sheet(isPresented: $showEditor, onDismiss: {
                editingEntry = nil
            }) {
                MosaicEditorSheet(entry: editingEntry) { saved in
                    if let existing = editingEntry, existing.id == saved.id {
                        store.updateEntry(saved)
                    } else {
                        store.addEntry(saved)
                    }
                    FeedbackHelper.save()
                    clearFiltersThatHide(saved)
                }
                .environmentObject(store)
            }
            .navigationDestination(for: MemoryEntry.self) { entry in
                MosaicDetailView(entryID: entry.id)
            }
            .sheet(isPresented: $showCollections) {
                CollectionsView()
                    .environmentObject(store)
            }
            .sheet(isPresented: $showCompare) {
                CompareMosaicsView()
                    .environmentObject(store)
            }
            .background(
                NavigationLink(
                    isActive: Binding(
                        get: { recallEntry != nil },
                        set: { active in
                            if !active { recallEntry = nil }
                        }
                    ),
                    destination: {
                        if let recallEntry {
                            MosaicDetailView(entryID: recallEntry.id)
                        } else {
                            EmptyView()
                        }
                    },
                    label: { EmptyView() }
                )
                .hidden()
            )
        }
    }

    private var createCollageButton: some View {
        Button {
            openNewCollage()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "plus.circle.fill")
                    .font(.title3)
                Text("New Collage")
                    .font(.headline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
            }
            .foregroundStyle(Color("AppBackground"))
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(
                        LinearGradient(
                            colors: [Color("AppPrimary"), Color("AppAccent")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .shadow(color: Color("AppPrimary").opacity(0.35), radius: 8, y: 4)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("New Collage")
    }

    private var bannerSection: some View {
        Image("BannerMosaic")
            .resizable()
            .scaledToFill()
            .frame(height: 140)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color("AppPrimary").opacity(0.3), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.25), radius: 8, y: 4)
    }

    private var controlsSection: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Color("AppTextSecondary"))
                TextField("", text: $searchText, prompt: Text("Search title, notes, emoji").foregroundColor(Color("AppTextSecondary")))
                    .foregroundStyle(Color("AppTextPrimary"))
            }
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 12).fill(Color("AppSurface")))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    filterChip(title: "All moods", selected: selectedMood == nil) {
                        selectedMood = nil
                    }
                    ForEach(MoodTag.allCases) { mood in
                        filterChip(title: "\(mood.emoji) \(mood.title)", selected: selectedMood == mood) {
                            selectedMood = mood
                        }
                    }
                }
            }

            HStack(spacing: 8) {
                Menu {
                    ForEach(MosaicSortOption.allCases) { option in
                        Button(option.title) {
                            FeedbackHelper.tap()
                            sortOption = option
                        }
                    }
                } label: {
                    Label(sortOption.title, systemImage: "arrow.up.arrow.down")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color("AppTextPrimary"))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(Color("AppSurface")))
                }

                toggleChip(title: "Pinned", isOn: $pinnedOnly)
                toggleChip(title: "Archived", isOn: $showArchived)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "square.grid.3x3.fill")
                .font(.system(size: 48))
                .foregroundStyle(Color("AppPrimary"))

            Text("No collages yet")
                .font(.title3.weight(.semibold))
                .foregroundStyle(Color("AppTextPrimary"))

            Text("Tap New Collage above to create your first one.")
                .font(.subheadline)
                .foregroundStyle(Color("AppTextSecondary"))
                .multilineTextAlignment(.center)

            Image("EmptyArt")
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 120)
                .opacity(0.85)
        }
        .padding(.vertical, 24)
    }

    private var filteredEmptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "line.3.horizontal.decrease.circle")
                .font(.system(size: 40))
                .foregroundStyle(Color("AppPrimary"))

            Text(archivedHiddenMessage)
                .font(.subheadline)
                .foregroundStyle(Color("AppTextSecondary"))
                .multilineTextAlignment(.center)

            Button("Clear Filters") {
                FeedbackHelper.tap()
                resetFilters()
            }
            .foregroundStyle(Color("AppPrimary"))
            .font(.subheadline.weight(.semibold))

            if store.entries.contains(where: \.isArchived) && !showArchived {
                Button("Show Archived") {
                    FeedbackHelper.tap()
                    showArchived = true
                    pinnedOnly = false
                    selectedMood = nil
                    searchText = ""
                }
                .foregroundStyle(Color("AppAccent"))
                .font(.subheadline.weight(.semibold))
            }

            Button {
                openNewCollage()
            } label: {
                Text("New Collage")
                    .font(.headline)
                    .foregroundStyle(Color("AppBackground"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color("AppPrimary")))
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 24)
        }
        .padding(.vertical, 24)
    }

    private var archivedHiddenMessage: String {
        if store.entries.contains(where: \.isArchived) && !showArchived && filtered.isEmpty {
            return "No active collages match. You may have archived items hidden."
        }
        return "No collages match these filters."
    }

    private var entriesList: some View {
        LazyVStack(spacing: 12) {
            ForEach(filtered) { entry in
                NavigationLink(value: entry) {
                    MemoryEntryRow(entry: entry, captionCount: store.captions(for: entry.id).count)
                }
                .buttonStyle(.plain)
                .contextMenu {
                    Button {
                        openEdit(entry)
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }

                    Button {
                        FeedbackHelper.tap()
                        store.togglePin(for: entry)
                    } label: {
                        Label(entry.isPinned ? "Unpin" : "Pin", systemImage: entry.isPinned ? "pin.slash" : "pin")
                    }

                    Button {
                        FeedbackHelper.tap()
                        store.toggleArchive(for: entry)
                    } label: {
                        Label(entry.isArchived ? "Unarchive" : "Archive", systemImage: entry.isArchived ? "archivebox" : "archivebox.fill")
                    }

                    Button(role: .destructive) {
                        FeedbackHelper.delete()
                        store.deleteEntry(entry)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
        }
    }

    private func openNewCollage() {
        FeedbackHelper.tap()
        editingEntry = nil
        showEditor = true
    }

    private func openEdit(_ entry: MemoryEntry) {
        FeedbackHelper.tap()
        editingEntry = entry
        showEditor = true
    }

    private func openCompare() {
        if store.entries.filter({ !$0.isArchived }).count < 2 {
            showCompareNeedAlert = true
        } else {
            showCompare = true
        }
    }

    private func openRecall() {
        if let entry = store.randomRecallEntry() {
            recallEntry = entry
        } else {
            showRecallNeedAlert = true
        }
    }

    private func resetFilters() {
        searchText = ""
        selectedMood = nil
        pinnedOnly = false
        sortOption = .newest
        showArchived = store.entries.contains(where: \.isArchived) && store.entries.allSatisfy(\.isArchived)
    }

    private func clearFiltersThatHide(_ entry: MemoryEntry) {
        if pinnedOnly && !entry.isPinned { pinnedOnly = false }
        if !showArchived && entry.isArchived { showArchived = true }
        if let mood = selectedMood, entry.moodTag != mood { selectedMood = nil }
        if !searchText.isEmpty { searchText = "" }
    }

    private func filterChip(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            FeedbackHelper.tap()
            action()
        } label: {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(selected ? Color("AppBackground") : Color("AppTextPrimary"))
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(Capsule().fill(selected ? Color("AppPrimary") : Color("AppSurface")))
        }
        .buttonStyle(.plain)
    }

    private func toggleChip(title: String, isOn: Binding<Bool>) -> some View {
        Button {
            FeedbackHelper.tap()
            isOn.wrappedValue.toggle()
        } label: {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(isOn.wrappedValue ? Color("AppBackground") : Color("AppTextPrimary"))
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(Capsule().fill(isOn.wrappedValue ? Color("AppPrimary") : Color("AppSurface")))
        }
        .buttonStyle(.plain)
    }
}
