import Foundation

struct AchievementDefinition: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let description: String
    let iconName: String
    let emoji: String

    static let all: [AchievementDefinition] = [
        AchievementDefinition(id: "first_step", title: "First Step", description: "Create your first collage", iconName: "star.fill", emoji: "⭐"),
        AchievementDefinition(id: "collage_enthusiast", title: "Collage Enthusiast", description: "Create 10 collages", iconName: "square.grid.2x2.fill", emoji: "🖼️"),
        AchievementDefinition(id: "annotation_master", title: "Annotation Master", description: "Write 25 captions", iconName: "text.quote", emoji: "📝"),
        AchievementDefinition(id: "memory_keeper", title: "Streak Keeper", description: "Maintain a 7-day streak", iconName: "flame.fill", emoji: "🔥"),
        AchievementDefinition(id: "fifty_memories", title: "+50 Collages", description: "Create 50 collages", iconName: "photo.stack.fill", emoji: "📚"),
        AchievementDefinition(id: "favourite_collector", title: "Favourite Collector", description: "Favorite 5 collections", iconName: "heart.fill", emoji: "💖"),
        AchievementDefinition(id: "twentyfive_favourites", title: "All Favourites", description: "Favorite all 10 collections", iconName: "heart.circle.fill", emoji: "💝"),
        AchievementDefinition(id: "power_user", title: "Power User", description: "Write 50 captions", iconName: "bolt.fill", emoji: "⚡")
    ]

    func isUnlocked(entries: Int, captions: Int, favourites: Int, streakDays: Int) -> Bool {
        switch id {
        case "first_step": return entries >= 1
        case "collage_enthusiast": return entries >= 10
        case "annotation_master": return captions >= 25
        case "memory_keeper": return streakDays >= 7
        case "fifty_memories": return entries >= 50
        case "favourite_collector": return favourites >= 5
        case "twentyfive_favourites": return favourites >= 10
        case "power_user": return captions >= 50
        default: return false
        }
    }
}
