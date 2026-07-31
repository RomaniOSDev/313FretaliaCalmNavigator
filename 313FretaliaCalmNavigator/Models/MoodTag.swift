import Foundation

enum MoodTag: String, Codable, CaseIterable, Identifiable, Hashable {
    case calm
    case joy
    case nostalgia
    case energy
    case peace

    var id: String { rawValue }

    var title: String {
        switch self {
        case .calm: return "Calm"
        case .joy: return "Joy"
        case .nostalgia: return "Nostalgia"
        case .energy: return "Energy"
        case .peace: return "Peace"
        }
    }

    var emoji: String {
        switch self {
        case .calm: return "🌊"
        case .joy: return "☀️"
        case .nostalgia: return "🍂"
        case .energy: return "⚡"
        case .peace: return "🕊️"
        }
    }
}

enum MosaicSortOption: String, CaseIterable, Identifiable {
    case newest
    case oldest
    case mostCaptions
    case recentlyOpened
    case pinnedFirst

    var id: String { rawValue }

    var title: String {
        switch self {
        case .newest: return "Newest"
        case .oldest: return "Oldest"
        case .mostCaptions: return "Most Captions"
        case .recentlyOpened: return "Recently Opened"
        case .pinnedFirst: return "Pinned First"
        }
    }
}

enum EmojiPack: String, CaseIterable, Identifiable {
    case classic
    case nature
    case celebration
    case cozy

    var id: String { rawValue }

    var title: String {
        switch self {
        case .classic: return "Classic"
        case .nature: return "Nature"
        case .celebration: return "Celebration"
        case .cozy: return "Cozy"
        }
    }

    var icons: [String] {
        switch self {
        case .classic: return ["📸", "🎨", "🌟", "💫", "🎭", "🎪", "🌈", "✨"]
        case .nature: return ["🌿", "🌸", "🍃", "🌙", "🌊", "🔥", "☁️", "🪐"]
        case .celebration: return ["🎉", "🥳", "🎈", "🎁", "🥂", "🎊", "⭐️", "💫"]
        case .cozy: return ["☕", "📖", "🕯️", "🧸", "🎧", "🛋️", "🍫", "🪴"]
        }
    }
}

enum CaptionTemplate {
    static let all: [String] = [
        "I felt…",
        "This reminds me of…",
        "Today I noticed…",
        "A quiet moment when…",
        "I want to remember…",
        "Looking back,…"
    ]
}

struct DailyReflection: Codable, Identifiable, Equatable {
    let id: UUID
    var text: String
    var date: Date
    var linkedEntryId: UUID?

    init(
        id: UUID = UUID(),
        text: String,
        date: Date = Date(),
        linkedEntryId: UUID? = nil
    ) {
        self.id = id
        self.text = text
        self.date = date
        self.linkedEntryId = linkedEntryId
    }
}

struct CompareInsight: Codable, Identifiable, Equatable {
    let id: UUID
    var leftEntryId: UUID
    var rightEntryId: UUID
    var preferredEntryId: UUID?
    var note: String
    var date: Date

    init(
        id: UUID = UUID(),
        leftEntryId: UUID,
        rightEntryId: UUID,
        preferredEntryId: UUID? = nil,
        note: String,
        date: Date = Date()
    ) {
        self.id = id
        self.leftEntryId = leftEntryId
        self.rightEntryId = rightEntryId
        self.preferredEntryId = preferredEntryId
        self.note = note
        self.date = date
    }
}
