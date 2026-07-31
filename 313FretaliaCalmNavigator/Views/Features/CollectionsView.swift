import SwiftUI

struct CollectionsView: View {
    @EnvironmentObject var store: AppDataStore
    @Environment(\.dismiss) private var dismiss
    @State private var createdFlash = false

    var body: some View {
        NavigationStack {
            ScreenBackground {
                ScrollView {
                    VStack(spacing: 12) {
                        Text("Favorite collections for inspiration, or turn one into a new collage.")
                            .font(.subheadline)
                            .foregroundStyle(Color("AppTextSecondary"))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.bottom, 4)

                        if createdFlash {
                            Text("Collage created from collection.")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color("AppPrimary"))
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        ForEach(PredefinedCollections.all) { collection in
                            VStack(alignment: .leading, spacing: 10) {
                                CollectionRow(
                                    collection: collection,
                                    isFavourite: store.isFavourite(collectionId: collection.id)
                                ) {
                                    FeedbackHelper.tap()
                                    store.toggleFavourite(collectionId: collection.id)
                                }

                                Button {
                                    FeedbackHelper.tap()
                                    let entry = MemoryEntry(
                                        title: collection.title,
                                        iconEmoji: collection.emoji,
                                        description: collection.description,
                                        moodTag: .calm
                                    )
                                    store.addEntry(entry)
                                    FeedbackHelper.save()
                                    withAnimation { createdFlash = true }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                                        dismiss()
                                    }
                                } label: {
                                    Label("Create Collage", systemImage: "plus.circle.fill")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(Color("AppPrimary"))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(Color("AppBackground").opacity(0.55))
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Collections")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .preferredColorScheme(.dark)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color("AppPrimary"))
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
