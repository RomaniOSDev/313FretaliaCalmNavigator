import Foundation

struct Caption: Codable, Identifiable, Equatable {
    let id: UUID
    var text: String
    var date: Date
    var mediaId: UUID

    init(
        id: UUID = UUID(),
        text: String,
        date: Date = Date(),
        mediaId: UUID
    ) {
        self.id = id
        self.text = text
        self.date = date
        self.mediaId = mediaId
    }
}
