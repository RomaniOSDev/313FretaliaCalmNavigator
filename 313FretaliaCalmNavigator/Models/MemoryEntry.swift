import Foundation

struct MemoryEntry: Codable, Identifiable, Equatable, Hashable {
    let id: UUID
    var title: String
    var date: Date
    var iconEmoji: String
    var description: String
    var moodTag: MoodTag?
    var isPinned: Bool
    var isArchived: Bool
    var lastOpenedAt: Date?

    init(
        id: UUID = UUID(),
        title: String,
        date: Date = Date(),
        iconEmoji: String,
        description: String,
        moodTag: MoodTag? = nil,
        isPinned: Bool = false,
        isArchived: Bool = false,
        lastOpenedAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.date = date
        self.iconEmoji = iconEmoji
        self.description = description
        self.moodTag = moodTag
        self.isPinned = isPinned
        self.isArchived = isArchived
        self.lastOpenedAt = lastOpenedAt
    }

    enum CodingKeys: String, CodingKey {
        case id, title, date, iconEmoji, description, moodTag, isPinned, isArchived, lastOpenedAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        date = try container.decode(Date.self, forKey: .date)
        iconEmoji = try container.decode(String.self, forKey: .iconEmoji)
        description = try container.decode(String.self, forKey: .description)
        moodTag = try container.decodeIfPresent(MoodTag.self, forKey: .moodTag)
        isPinned = try container.decodeIfPresent(Bool.self, forKey: .isPinned) ?? false
        isArchived = try container.decodeIfPresent(Bool.self, forKey: .isArchived) ?? false
        lastOpenedAt = try container.decodeIfPresent(Date.self, forKey: .lastOpenedAt)
    }
}
