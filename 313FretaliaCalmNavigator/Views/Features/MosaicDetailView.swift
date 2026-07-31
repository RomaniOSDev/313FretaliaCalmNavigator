import SwiftUI

struct MosaicDetailView: View {
    @EnvironmentObject var store: AppDataStore
    @Environment(\.scenePhase) private var scenePhase

    let entryID: UUID
    @State private var showCaptionEditor = false
    @State private var editingCaption: Caption?
    @State private var showSuccess = false
    @State private var showEditor = false

    @State private var focusSecondsRemaining = 0
    @State private var focusRunning = false
    @State private var selectedFocusMinutes = 3
    @State private var uncommittedFocusSeconds = 0

    private var entry: MemoryEntry? {
        store.entry(for: entryID)
    }

    private var linkedCaptions: [Caption] {
        store.captions(for: entryID)
    }

    var body: some View {
        ScreenBackground {
            ScrollView {
                if let entry {
                    VStack(alignment: .leading, spacing: 20) {
                        header(entry)
                        descriptionBlock(entry)
                        focusTimerCard
                        captionsSection
                        Image("DecorBadge")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 80)
                            .frame(maxWidth: .infinity)
                            .opacity(0.7)
                    }
                    .padding(16)
                    .padding(.bottom, 32)
                } else {
                    Text("This collage is no longer available.")
                        .foregroundStyle(Color("AppTextSecondary"))
                        .padding()
                }
            }
        }
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if let entry {
                    Button {
                        FeedbackHelper.tap()
                        store.togglePin(for: entry)
                    } label: {
                        Image(systemName: entry.isPinned ? "pin.fill" : "pin")
                            .foregroundStyle(Color("AppPrimary"))
                    }
                    .accessibilityLabel(entry.isPinned ? "Unpin" : "Pin")
                }
            }

            ToolbarItem(placement: .topBarTrailing) {
                if entry != nil {
                    Button {
                        FeedbackHelper.tap()
                        showEditor = true
                    } label: {
                        Image(systemName: "pencil")
                            .foregroundStyle(Color("AppPrimary"))
                    }
                    .accessibilityLabel("Edit")
                }
            }
        }
        .sheet(isPresented: $showCaptionEditor, onDismiss: {
            editingCaption = nil
        }) {
            CaptionEditorSheet(
                caption: editingCaption,
                preselectedMediaId: entryID
            ) { caption in
                if editingCaption != nil {
                    store.updateCaption(caption)
                } else {
                    store.addCaption(caption)
                }
                FeedbackHelper.save()
                showSuccess = true
            }
            .environmentObject(store)
        }
        .sheet(isPresented: $showEditor) {
            if let entry {
                MosaicEditorSheet(entry: entry) { saved in
                    store.updateEntry(saved)
                    FeedbackHelper.save()
                }
                .environmentObject(store)
            }
        }
        .successCheckOverlay(
            isShowing: $showSuccess,
            message: editingCaption == nil ? "Caption Added!" : "Caption Updated!"
        )
        .onAppear {
            store.markOpened(entryId: entryID)
            if focusSecondsRemaining == 0 {
                focusSecondsRemaining = selectedFocusMinutes * 60
            }
        }
        .onChange(of: scenePhase) { phase in
            if phase != .active {
                pauseFocus()
            }
        }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in
            guard focusRunning else { return }
            if focusSecondsRemaining > 0 {
                focusSecondsRemaining -= 1
                uncommittedFocusSeconds += 1
            } else {
                completeFocusSession()
            }
        }
    }

    private func header(_ entry: MemoryEntry) -> some View {
        HStack(spacing: 16) {
            Text(entry.iconEmoji)
                .font(.system(size: 56))
                .frame(width: 80, height: 80)
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(Color("AppSurface"))
                        .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
                )

            VStack(alignment: .leading, spacing: 6) {
                Text(entry.title)
                    .font(.title2.bold())
                    .foregroundStyle(Color("AppTextPrimary"))

                Text(entry.date, style: .date)
                    .font(.subheadline)
                    .foregroundStyle(Color("AppPrimary"))

                if let mood = entry.moodTag {
                    Text("\(mood.emoji) \(mood.title)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color("AppTextSecondary"))
                }
            }
        }
    }

    private func descriptionBlock(_ entry: MemoryEntry) -> some View {
        Text(entry.description.isEmpty ? "No description yet." : entry.description)
            .font(.body)
            .foregroundStyle(Color("AppTextSecondary"))
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color("AppSurface"))
                    .shadow(color: .black.opacity(0.15), radius: 6, y: 3)
            )
    }

    private var focusTimerCard: some View {
        GradientCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "timer")
                        .foregroundStyle(Color("AppPrimary"))
                    Text("Focus Session")
                        .font(.headline)
                        .foregroundStyle(Color("AppTextPrimary"))
                    Spacer()
                    Text(timeLabel)
                        .font(.title3.monospacedDigit().weight(.bold))
                        .foregroundStyle(Color("AppPrimary"))
                }

                Text("Sit with this collage. Timer pauses in background. Minutes save only when the session finishes.")
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))

                HStack(spacing: 8) {
                    ForEach([1, 3, 5], id: \.self) { minutes in
                        Button {
                            FeedbackHelper.tap()
                            guard !focusRunning else { return }
                            selectedFocusMinutes = minutes
                            focusSecondsRemaining = minutes * 60
                            uncommittedFocusSeconds = 0
                        } label: {
                            Text("\(minutes)m")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(selectedFocusMinutes == minutes ? Color("AppBackground") : Color("AppTextPrimary"))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Capsule().fill(selectedFocusMinutes == minutes ? Color("AppPrimary") : Color("AppBackground").opacity(0.5)))
                        }
                        .buttonStyle(.plain)
                        .disabled(focusRunning)
                    }

                    Spacer()

                    Button {
                        FeedbackHelper.tap()
                        if focusRunning {
                            pauseFocus()
                        } else {
                            startFocus()
                        }
                    } label: {
                        Text(focusRunning ? "Pause" : "Start")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color("AppBackground"))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(Capsule().fill(Color("AppPrimary")))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var captionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Captions")
                    .font(.headline)
                    .foregroundStyle(Color("AppTextPrimary"))

                Spacer()

                Button {
                    FeedbackHelper.tap()
                    editingCaption = nil
                    showCaptionEditor = true
                } label: {
                    Label("Add Caption", systemImage: "plus.circle.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color("AppPrimary"))
                }
            }

            if linkedCaptions.isEmpty {
                Text("No captions yet. Tap Add Caption to link one.")
                    .font(.subheadline)
                    .foregroundStyle(Color("AppTextSecondary"))
                    .padding(.vertical, 8)
            } else {
                ForEach(linkedCaptions) { caption in
                    Button {
                        FeedbackHelper.tap()
                        editingCaption = caption
                        showCaptionEditor = true
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(caption.text)
                                .font(.subheadline)
                                .foregroundStyle(Color("AppTextPrimary"))
                                .multilineTextAlignment(.leading)

                            Text(caption.date, style: .date)
                                .font(.caption)
                                .foregroundStyle(Color("AppTextSecondary"))
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color("AppSurface").opacity(0.9))
                        )
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button {
                            editingCaption = caption
                            showCaptionEditor = true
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

    private var timeLabel: String {
        let total = focusRunning || focusSecondsRemaining > 0
            ? focusSecondsRemaining
            : selectedFocusMinutes * 60
        return String(format: "%d:%02d", total / 60, total % 60)
    }

    private func startFocus() {
        if focusSecondsRemaining <= 0 {
            focusSecondsRemaining = selectedFocusMinutes * 60
            uncommittedFocusSeconds = 0
        }
        focusRunning = true
    }

    private func pauseFocus() {
        focusRunning = false
    }

    private func completeFocusSession() {
        focusRunning = false
        let minutes = max(1, Int(ceil(Double(uncommittedFocusSeconds) / 60.0)))
        store.addFocusMinutes(minutes)
        uncommittedFocusSeconds = 0
        FeedbackHelper.success()
        focusSecondsRemaining = selectedFocusMinutes * 60
    }
}
