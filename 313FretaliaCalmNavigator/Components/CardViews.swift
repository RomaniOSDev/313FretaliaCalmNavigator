import SwiftUI

struct GradientCard<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color("AppSurface"),
                                Color("AppSurface").opacity(0.85)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color("AppPrimary").opacity(0.15), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.25), radius: 8, y: 4)
            )
    }
}

struct MemoryEntryRow: View {
    let entry: MemoryEntry
    var captionCount: Int = 0

    var body: some View {
        HStack(spacing: 14) {
            Text(entry.iconEmoji)
                .font(.system(size: 36))
                .frame(width: 52, height: 52)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color("AppBackground").opacity(0.6))
                )

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    if entry.isPinned {
                        Image(systemName: "pin.fill")
                            .font(.caption2)
                            .foregroundStyle(Color("AppPrimary"))
                    }
                    Text(entry.title)
                        .font(.headline)
                        .foregroundStyle(Color("AppTextPrimary"))
                        .lineLimit(1)
                    if entry.isArchived {
                        Text("Archived")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(Color("AppTextSecondary"))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(Color("AppBackground").opacity(0.7)))
                    }
                }

                Text(entry.description)
                    .font(.subheadline)
                    .foregroundStyle(Color("AppTextSecondary"))
                    .lineLimit(2)

                HStack(spacing: 8) {
                    Text(entry.date, style: .date)
                        .font(.caption)
                        .foregroundStyle(Color("AppPrimary"))

                    if let mood = entry.moodTag {
                        Text("\(mood.emoji) \(mood.title)")
                            .font(.caption2)
                            .foregroundStyle(Color("AppTextSecondary"))
                    }

                    if captionCount > 0 {
                        Text("\(captionCount) captions")
                            .font(.caption2)
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color("AppTextSecondary"))
        }
        .padding(14)
        .opacity(entry.isArchived ? 0.7 : 1)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color("AppSurface"))
                .shadow(color: .black.opacity(0.2), radius: 6, y: 3)
        )
    }
}

struct CaptionRow: View {
    let caption: Caption
    let mosaicTitle: String
    let mosaicEmoji: String

    var body: some View {
        HStack(spacing: 14) {
            Text(mosaicEmoji)
                .font(.system(size: 28))
                .frame(width: 44, height: 44)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color("AppBackground").opacity(0.6))
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(caption.text)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color("AppTextPrimary"))
                    .lineLimit(2)

                Text(mosaicTitle)
                    .font(.caption)
                    .foregroundStyle(Color("AppPrimary"))

                Text(caption.date, style: .date)
                    .font(.caption2)
                    .foregroundStyle(Color("AppTextSecondary"))
            }

            Spacer()
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color("AppSurface"))
                .shadow(color: .black.opacity(0.2), radius: 6, y: 3)
        )
    }
}

struct CollectionRow: View {
    let collection: CollectionItem
    let isFavourite: Bool
    var onToggleFavourite: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Text(collection.emoji)
                .font(.system(size: 32))
                .frame(width: 48, height: 48)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color("AppBackground").opacity(0.6))
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(collection.title)
                    .font(.headline)
                    .foregroundStyle(Color("AppTextPrimary"))

                Text(collection.description)
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))
                    .lineLimit(2)
            }

            Spacer()

            Button {
                onToggleFavourite()
            } label: {
                Image(systemName: isFavourite ? "heart.fill" : "heart")
                    .font(.title3)
                    .foregroundStyle(isFavourite ? Color("AppPrimary") : Color("AppTextSecondary"))
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color("AppSurface"))
                .shadow(color: .black.opacity(0.2), radius: 6, y: 3)
        )
    }
}
