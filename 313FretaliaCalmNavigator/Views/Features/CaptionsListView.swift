import SwiftUI

struct CaptionsListView: View {
    @EnvironmentObject var store: AppDataStore
    @Binding var selectedTab: AppTab
    @State private var showEditor = false
    @State private var editingCaption: Caption?

    private var hasCollages: Bool {
        !store.entries.filter { !$0.isArchived }.isEmpty
    }

    var body: some View {
        NavigationStack {
            ScreenBackground {
                ScrollView {
                    VStack(spacing: 16) {
                        if hasCollages {
                            createCaptionButton
                        }

                        if store.captions.isEmpty {
                            emptyState
                        } else {
                            captionsList
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 120)
                }
            }
            .navigationTitle("Captions")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        FeedbackHelper.tap()
                        if hasCollages {
                            editingCaption = nil
                            showEditor = true
                        } else {
                            selectedTab = .mosaic
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(Color("AppPrimary"))
                    }
                    .accessibilityLabel(hasCollages ? "New Caption" : "Go to Mosaic")
                }
            }
            .overlay(alignment: .bottomTrailing) {
                if hasCollages {
                    FloatingActionButton {
                        FeedbackHelper.tap()
                        editingCaption = nil
                        showEditor = true
                    }
                    .padding(.trailing, 20)
                    .padding(.bottom, 12)
                    .accessibilityLabel("New Caption")
                }
            }
            .sheet(isPresented: $showEditor, onDismiss: {
                editingCaption = nil
            }) {
                CaptionEditorSheet(caption: editingCaption) { saved in
                    if let existing = editingCaption, existing.id == saved.id {
                        store.updateCaption(saved)
                    } else {
                        store.addCaption(saved)
                    }
                    FeedbackHelper.save()
                }
                .environmentObject(store)
            }
        }
    }

    private var createCaptionButton: some View {
        Button {
            FeedbackHelper.tap()
            editingCaption = nil
            showEditor = true
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "plus.circle.fill")
                    .font(.title3)
                Text("New Caption")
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
            )
        }
        .buttonStyle(.plain)
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: hasCollages ? "text.bubble.fill" : "square.grid.3x3.fill")
                .font(.system(size: 56))
                .foregroundStyle(Color("AppPrimary"))

            Text(hasCollages ? "No captions yet" : "Create a collage first")
                .font(.title3.weight(.semibold))
                .foregroundStyle(Color("AppTextPrimary"))
                .multilineTextAlignment(.center)

            Text(
                hasCollages
                    ? "Tap New Caption above to write your first note."
                    : "Captions link to collages. Add a collage on the Mosaic tab first."
            )
            .font(.subheadline)
            .foregroundStyle(Color("AppTextSecondary"))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)

            if !hasCollages {
                Button {
                    FeedbackHelper.tap()
                    selectedTab = .mosaic
                } label: {
                    Text("Go to Mosaic")
                        .font(.headline)
                        .foregroundStyle(Color("AppBackground"))
                        .frame(maxWidth: .infinity)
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
                        )
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 24)
            }

            Image("EmptyArt")
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 140)
                .opacity(0.85)
        }
        .padding(.vertical, 32)
    }

    private var captionsList: some View {
        LazyVStack(spacing: 12) {
            ForEach(store.captions) { caption in
                if let entry = store.entry(for: caption.mediaId) {
                    Button {
                        FeedbackHelper.tap()
                        editingCaption = caption
                        showEditor = true
                    } label: {
                        CaptionRow(caption: caption, mosaicTitle: entry.title, mosaicEmoji: entry.iconEmoji)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button {
                            editingCaption = caption
                            showEditor = true
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }

                        Button(role: .destructive) {
                            FeedbackHelper.delete()
                            store.deleteCaption(caption)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
        }
    }
}
