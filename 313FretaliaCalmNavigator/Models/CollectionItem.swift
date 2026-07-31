import Foundation

struct CollectionItem: Identifiable, Equatable {
    let id: String
    let title: String
    let description: String
    let emoji: String
}

enum PredefinedCollections {
    static let all: [CollectionItem] = [
        CollectionItem(id: "travel", title: "Travel Moments", description: "Adventures and destinations worth remembering", emoji: "✈️"),
        CollectionItem(id: "family", title: "Family Gatherings", description: "Precious time spent with loved ones", emoji: "👨‍👩‍👧‍👦"),
        CollectionItem(id: "celebrations", title: "Celebrations", description: "Birthdays, holidays, and special occasions", emoji: "🎉"),
        CollectionItem(id: "nature", title: "Nature Escapes", description: "Outdoor beauty and peaceful landscapes", emoji: "🌿"),
        CollectionItem(id: "food", title: "Food & Dining", description: "Memorable meals and culinary discoveries", emoji: "🍽️"),
        CollectionItem(id: "friends", title: "Friends Forever", description: "Laughs and memories with your crew", emoji: "🤝"),
        CollectionItem(id: "creative", title: "Creative Projects", description: "Art, crafts, and inspired creations", emoji: "🎨"),
        CollectionItem(id: "milestones", title: "Life Milestones", description: "Achievements and turning points", emoji: "🏆"),
        CollectionItem(id: "pets", title: "Furry Friends", description: "Adorable moments with your pets", emoji: "🐾"),
        CollectionItem(id: "seasonal", title: "Seasonal Highlights", description: "Best moments from each season", emoji: "🍂")
    ]
}
