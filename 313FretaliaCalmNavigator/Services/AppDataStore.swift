import Foundation
import Combine

final class AppDataStore: ObservableObject {
    static let shared = AppDataStore()

    private static let storageKey = "AppDataStore.v1"
    private static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar.current
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    @Published var hasSeenOnboarding: Bool = false
    @Published var entries: [MemoryEntry] = []
    @Published var captions: [Caption] = []
    @Published var favouriteCollections: [String] = []
    @Published var preferredIconSet: [String] = EmojiPack.classic.icons
    @Published var totalSessionsCompleted: Int = 0
    @Published var totalMinutesUsed: Int = 0
    @Published var streakDays: Int = 0
    @Published var lastActivityDate: Date?
    @Published var achievementsUnlocked: [String] = []
    @Published var newlyUnlockedAchievement: AchievementDefinition?
    @Published var soundEnabled: Bool = true
    @Published var hapticEnabled: Bool = true
    @Published var dailyReflections: [DailyReflection] = []
    @Published var compareInsights: [CompareInsight] = []
    @Published var activityByDay: [String: Int] = [:]
    @Published var dailyReminderEnabled: Bool = true
    @Published var lastReminderDismissedDay: String?
    @Published var selectedEmojiPack: String = EmojiPack.classic.rawValue

    private var cancellables = Set<AnyCancellable>()
    private var sessionStart: Date?

    private struct PersistedData: Codable {
        var hasSeenOnboarding: Bool
        var entries: [MemoryEntry]
        var captions: [Caption]
        var favouriteCollections: [String]
        var preferredIconSet: [String]
        var totalSessionsCompleted: Int
        var totalMinutesUsed: Int
        var streakDays: Int
        var lastActivityDate: Date?
        var achievementsUnlocked: [String]
        var soundEnabled: Bool?
        var hapticEnabled: Bool?
        var dailyReflections: [DailyReflection]?
        var compareInsights: [CompareInsight]?
        var activityByDay: [String: Int]?
        var dailyReminderEnabled: Bool?
        var lastReminderDismissedDay: String?
        var selectedEmojiPack: String?
    }

    init() {
        load()
        sessionStart = Date()
        totalSessionsCompleted += 1
        save()

        NotificationCenter.default.publisher(for: .dataReset)
            .sink { [weak self] _ in
                self?.reloadAfterReset()
            }
            .store(in: &cancellables)

        $entries.dropFirst().sink { [weak self] _ in self?.save(); self?.checkAchievements() }.store(in: &cancellables)
        $captions.dropFirst().sink { [weak self] _ in self?.save(); self?.checkAchievements() }.store(in: &cancellables)
        $favouriteCollections.dropFirst().sink { [weak self] _ in self?.save(); self?.checkAchievements() }.store(in: &cancellables)
        $hasSeenOnboarding.dropFirst().sink { [weak self] _ in self?.save() }.store(in: &cancellables)
        $achievementsUnlocked.dropFirst().sink { [weak self] _ in self?.save() }.store(in: &cancellables)
        $streakDays.dropFirst().sink { [weak self] _ in self?.save() }.store(in: &cancellables)
        $soundEnabled.dropFirst().sink { [weak self] _ in self?.save() }.store(in: &cancellables)
        $hapticEnabled.dropFirst().sink { [weak self] _ in self?.save() }.store(in: &cancellables)
        $dailyReflections.dropFirst().sink { [weak self] _ in self?.save() }.store(in: &cancellables)
        $compareInsights.dropFirst().sink { [weak self] _ in self?.save() }.store(in: &cancellables)
        $activityByDay.dropFirst().sink { [weak self] _ in self?.save() }.store(in: &cancellables)
        $dailyReminderEnabled.dropFirst().sink { [weak self] _ in self?.save() }.store(in: &cancellables)
        $lastReminderDismissedDay.dropFirst().sink { [weak self] _ in self?.save() }.store(in: &cancellables)
        $preferredIconSet.dropFirst().sink { [weak self] _ in self?.save() }.store(in: &cancellables)
        $selectedEmojiPack.dropFirst().sink { [weak self] _ in self?.save() }.store(in: &cancellables)
    }

    // MARK: - Mosaic

    func addEntry(_ entry: MemoryEntry) {
        entries.insert(entry, at: 0)
        recordActivity()
        checkAchievements()
        save()
    }

    func updateEntry(_ entry: MemoryEntry) {
        guard let index = entries.firstIndex(where: { $0.id == entry.id }) else { return }
        entries[index] = entry
        recordActivity()
        save()
    }

    func deleteEntry(_ entry: MemoryEntry) {
        entries.removeAll { $0.id == entry.id }
        captions.removeAll { $0.mediaId == entry.id }
        recordActivity()
        checkAchievements()
        save()
    }

    func entry(for id: UUID) -> MemoryEntry? {
        entries.first { $0.id == id }
    }

    func togglePin(for entry: MemoryEntry) {
        guard let index = entries.firstIndex(where: { $0.id == entry.id }) else { return }
        entries[index].isPinned.toggle()
        recordActivity()
        save()
    }

    func toggleArchive(for entry: MemoryEntry) {
        guard let index = entries.firstIndex(where: { $0.id == entry.id }) else { return }
        entries[index].isArchived.toggle()
        recordActivity()
        save()
    }

    func markOpened(entryId: UUID) {
        guard let index = entries.firstIndex(where: { $0.id == entryId }) else { return }
        entries[index].lastOpenedAt = Date()
        save()
    }

    func filteredEntries(
        search: String,
        mood: MoodTag?,
        showArchived: Bool,
        favouritesOnly: Bool,
        sort: MosaicSortOption
    ) -> [MemoryEntry] {
        var result = entries.filter { entry in
            if !showArchived && entry.isArchived { return false }
            if let mood, entry.moodTag != mood { return false }
            if favouritesOnly && !entry.isPinned { return false }
            if search.isEmpty { return true }
            let query = search.lowercased()
            return entry.title.lowercased().contains(query)
                || entry.description.lowercased().contains(query)
                || entry.iconEmoji.contains(search)
                || (entry.moodTag?.title.lowercased().contains(query) ?? false)
        }

        switch sort {
        case .newest:
            result.sort { $0.date > $1.date }
        case .oldest:
            result.sort { $0.date < $1.date }
        case .mostCaptions:
            result.sort { captions(for: $0.id).count > captions(for: $1.id).count }
        case .recentlyOpened:
            result.sort { ($0.lastOpenedAt ?? .distantPast) > ($1.lastOpenedAt ?? .distantPast) }
        case .pinnedFirst:
            result.sort {
                if $0.isPinned != $1.isPinned { return $0.isPinned && !$1.isPinned }
                return $0.date > $1.date
            }
        }
        return result
    }

    func randomRecallEntry() -> MemoryEntry? {
        let calendar = Calendar.current
        let now = Date()
        let active = entries.filter { !$0.isArchived }
        guard !active.isEmpty else { return nil }

        let yearAgo = calendar.date(byAdding: .year, value: -1, to: now) ?? now
        let monthAgo = calendar.date(byAdding: .month, value: -1, to: now) ?? now

        let fromYear = active.filter { $0.date <= yearAgo }
        if let pick = fromYear.randomElement() { return pick }

        let fromMonth = active.filter { $0.date <= monthAgo }
        if let pick = fromMonth.randomElement() { return pick }

        return active.randomElement()
    }

    // MARK: - Captions

    func addCaption(_ caption: Caption) {
        captions.insert(caption, at: 0)
        recordActivity()
        checkAchievements()
        save()
    }

    func updateCaption(_ caption: Caption) {
        guard let index = captions.firstIndex(where: { $0.id == caption.id }) else { return }
        captions[index] = caption
        recordActivity()
        save()
    }

    func deleteCaption(_ caption: Caption) {
        captions.removeAll { $0.id == caption.id }
        recordActivity()
        checkAchievements()
        save()
    }

    func captions(for mediaId: UUID) -> [Caption] {
        captions.filter { $0.mediaId == mediaId }
    }

    // MARK: - Collections

    func toggleFavourite(collectionId: String) {
        if favouriteCollections.contains(collectionId) {
            favouriteCollections.removeAll { $0 == collectionId }
        } else {
            favouriteCollections.append(collectionId)
        }
        recordActivity()
        checkAchievements()
        save()
    }

    func isFavourite(collectionId: String) -> Bool {
        favouriteCollections.contains(collectionId)
    }

    // MARK: - Reflections

    var todaysReflection: DailyReflection? {
        let key = Self.dayKey(for: Date())
        return dailyReflections.first { Self.dayKey(for: $0.date) == key }
    }

    func saveTodaysReflection(text: String, linkedEntryId: UUID?) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let today = Date()
        let key = Self.dayKey(for: today)
        if let index = dailyReflections.firstIndex(where: { Self.dayKey(for: $0.date) == key }) {
            dailyReflections[index].text = trimmed
            dailyReflections[index].linkedEntryId = linkedEntryId
        } else {
            dailyReflections.insert(
                DailyReflection(text: trimmed, date: today, linkedEntryId: linkedEntryId),
                at: 0
            )
        }
        recordActivity()
        save()
    }

    // MARK: - Compare

    @discardableResult
    func saveCompareInsight(
        leftId: UUID,
        rightId: UUID,
        preferredId: UUID?,
        note: String,
        pinPreferred: Bool
    ) -> CompareInsight? {
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        guard leftId != rightId, !trimmed.isEmpty else { return nil }

        let insight = CompareInsight(
            leftEntryId: leftId,
            rightEntryId: rightId,
            preferredEntryId: preferredId,
            note: trimmed
        )
        compareInsights.insert(insight, at: 0)

        if pinPreferred, let preferredId, let entry = entry(for: preferredId), !entry.isPinned {
            togglePin(for: entry)
        }

        recordActivity()
        save()
        return insight
    }

    // MARK: - Focus timer

    func addFocusMinutes(_ minutes: Int) {
        guard minutes > 0 else { return }
        totalMinutesUsed += minutes
        recordActivity()
        save()
    }

    // MARK: - Emoji packs

    func applyEmojiPack(_ pack: EmojiPack) {
        selectedEmojiPack = pack.rawValue
        preferredIconSet = pack.icons
        save()
    }

    func updateCustomIcon(at index: Int, emoji: String) {
        guard preferredIconSet.indices.contains(index) else { return }
        let trimmed = emoji.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let first = trimmed.first else { return }
        preferredIconSet[index] = String(first)
        selectedEmojiPack = "custom"
        save()
    }

    // MARK: - Reminder

    var shouldShowDailyReminder: Bool {
        guard dailyReminderEnabled else { return false }
        let today = Self.dayKey(for: Date())
        if lastReminderDismissedDay == today { return false }
        if let last = lastActivityDate, Self.dayKey(for: last) == today {
            let count = activityByDay[today] ?? 0
            return count <= 1
        }
        return true
    }

    func dismissDailyReminder() {
        lastReminderDismissedDay = Self.dayKey(for: Date())
        save()
    }

    // MARK: - Heatmap helpers

    func activityCount(on day: Date) -> Int {
        activityByDay[Self.dayKey(for: day)] ?? 0
    }

    func heatmapDays(last days: Int = 84) -> [Date] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return (0..<days).compactMap { offset in
            calendar.date(byAdding: .day, value: -(days - 1 - offset), to: today)
        }
    }

    // MARK: - Onboarding

    func completeOnboarding() {
        hasSeenOnboarding = true
        recordActivity()
        save()
    }

    // MARK: - Reset

    static func resetAllData() {
        UserDefaults.standard.removeObject(forKey: storageKey)
        NotificationCenter.default.post(name: .dataReset, object: nil)
    }

    private func reloadAfterReset() {
        hasSeenOnboarding = false
        entries = []
        captions = []
        favouriteCollections = []
        preferredIconSet = EmojiPack.classic.icons
        totalSessionsCompleted = 1
        totalMinutesUsed = 0
        streakDays = 0
        lastActivityDate = nil
        achievementsUnlocked = []
        newlyUnlockedAchievement = nil
        soundEnabled = true
        hapticEnabled = true
        dailyReflections = []
        compareInsights = []
        activityByDay = [:]
        dailyReminderEnabled = true
        lastReminderDismissedDay = nil
        selectedEmojiPack = EmojiPack.classic.rawValue
        sessionStart = Date()
    }

    // MARK: - Activity & Streak

    func recordActivity() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let key = Self.dayKey(for: today)
        activityByDay[key, default: 0] += 1

        if let last = lastActivityDate {
            let lastDay = calendar.startOfDay(for: last)
            let diff = calendar.dateComponents([.day], from: lastDay, to: today).day ?? 0
            if diff == 1 {
                streakDays += 1
            } else if diff > 1 {
                streakDays = 1
            }
        } else {
            streakDays = 1
        }

        lastActivityDate = Date()
        checkAchievements()
    }

    func dismissAchievementBanner() {
        newlyUnlockedAchievement = nil
    }

    // MARK: - Achievements

    func checkAchievements() {
        let entryCount = entries.count
        let captionCount = captions.count
        let favCount = favouriteCollections.count

        for achievement in AchievementDefinition.all {
            guard !achievementsUnlocked.contains(achievement.id) else { continue }
            if achievement.isUnlocked(
                entries: entryCount,
                captions: captionCount,
                favourites: favCount,
                streakDays: streakDays
            ) {
                achievementsUnlocked.append(achievement.id)
                newlyUnlockedAchievement = achievement
                FeedbackHelper.success()
            }
        }
    }

    var unlockedAchievements: [AchievementDefinition] {
        AchievementDefinition.all.filter { achievementsUnlocked.contains($0.id) }
    }

    // MARK: - Persistence

    private func save() {
        let data = PersistedData(
            hasSeenOnboarding: hasSeenOnboarding,
            entries: entries,
            captions: captions,
            favouriteCollections: favouriteCollections,
            preferredIconSet: preferredIconSet,
            totalSessionsCompleted: totalSessionsCompleted,
            totalMinutesUsed: totalMinutesUsed,
            streakDays: streakDays,
            lastActivityDate: lastActivityDate,
            achievementsUnlocked: achievementsUnlocked,
            soundEnabled: soundEnabled,
            hapticEnabled: hapticEnabled,
            dailyReflections: dailyReflections,
            compareInsights: compareInsights,
            activityByDay: activityByDay,
            dailyReminderEnabled: dailyReminderEnabled,
            lastReminderDismissedDay: lastReminderDismissedDay,
            selectedEmojiPack: selectedEmojiPack
        )

        if let encoded = try? JSONEncoder().encode(data) {
            UserDefaults.standard.set(encoded, forKey: Self.storageKey)
        }
    }

    private func load() {
        guard let raw = UserDefaults.standard.data(forKey: Self.storageKey),
              let data = try? JSONDecoder().decode(PersistedData.self, from: raw) else { return }

        hasSeenOnboarding = data.hasSeenOnboarding
        entries = data.entries
        captions = data.captions
        favouriteCollections = data.favouriteCollections
        preferredIconSet = data.preferredIconSet
        totalSessionsCompleted = data.totalSessionsCompleted
        totalMinutesUsed = data.totalMinutesUsed
        streakDays = data.streakDays
        lastActivityDate = data.lastActivityDate
        achievementsUnlocked = data.achievementsUnlocked
        soundEnabled = data.soundEnabled ?? true
        hapticEnabled = data.hapticEnabled ?? true
        dailyReflections = data.dailyReflections ?? []
        compareInsights = data.compareInsights ?? []
        activityByDay = data.activityByDay ?? [:]
        dailyReminderEnabled = data.dailyReminderEnabled ?? true
        lastReminderDismissedDay = data.lastReminderDismissedDay
        selectedEmojiPack = data.selectedEmojiPack ?? EmojiPack.classic.rawValue
    }

    static func dayKey(for date: Date) -> String {
        dayFormatter.string(from: date)
    }
}
