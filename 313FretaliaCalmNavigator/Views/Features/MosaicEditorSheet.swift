import SwiftUI

struct MosaicEditorSheet: View {
    @EnvironmentObject var store: AppDataStore
    @Environment(\.dismiss) private var dismiss

    let entry: MemoryEntry?
    var onSave: (MemoryEntry) -> Void

    @State private var title = ""
    @State private var description = ""
    @State private var selectedEmoji = "📸"
    @State private var date = Date()
    @State private var selectedMood: MoodTag?
    @State private var shakeTrigger = 0

    private var isEditing: Bool { entry != nil }

    var body: some View {
        NavigationStack {
            ScreenBackground {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Choose Icon")
                            .font(.headline)
                            .foregroundStyle(Color("AppTextPrimary"))

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 12) {
                            ForEach(store.preferredIconSet, id: \.self) { emoji in
                                Button {
                                    FeedbackHelper.tap()
                                    selectedEmoji = emoji
                                } label: {
                                    Text(emoji)
                                        .font(.system(size: 32))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(
                                            RoundedRectangle(cornerRadius: 12)
                                                .fill(selectedEmoji == emoji ? Color("AppPrimary").opacity(0.3) : Color("AppSurface"))
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 12)
                                                        .stroke(selectedEmoji == emoji ? Color("AppPrimary") : Color.clear, lineWidth: 2)
                                                )
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        formField(title: "Title", text: $title, placeholder: "Collage title")

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Mood")
                                .font(.headline)
                                .foregroundStyle(Color("AppTextPrimary"))

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    moodChip(title: "None", selected: selectedMood == nil) {
                                        selectedMood = nil
                                    }
                                    ForEach(MoodTag.allCases) { mood in
                                        moodChip(title: "\(mood.emoji) \(mood.title)", selected: selectedMood == mood) {
                                            selectedMood = mood
                                        }
                                    }
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Description")
                                .font(.headline)
                                .foregroundStyle(Color("AppTextPrimary"))

                            TextEditor(text: $description)
                                .frame(minHeight: 100)
                                .padding(10)
                                .scrollContentBackground(.hidden)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color("AppSurface"))
                                )
                                .foregroundStyle(Color("AppTextPrimary"))
                                .tint(Color("AppPrimary"))
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Date")
                                .font(.headline)
                                .foregroundStyle(Color("AppTextPrimary"))

                            DatePicker("", selection: $date, displayedComponents: .date)
                                .labelsHidden()
                                .datePickerStyle(.compact)
                                .tint(Color("AppPrimary"))
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color("AppSurface"))
                                )
                                .colorScheme(.dark)
                        }
                    }
                    .padding(16)
                }
                .scrollDismissesKeyboard(.interactively)
                .dismissKeyboardOnTap()
            }
            .navigationTitle(isEditing ? "Edit Collage" : "New Collage")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        KeyboardDismiss.hide()
                        dismiss()
                    }
                    .foregroundStyle(Color("AppTextSecondary"))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .foregroundStyle(Color("AppPrimary"))
                        .fontWeight(.semibold)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        KeyboardDismiss.hide()
                    }
                    .foregroundStyle(Color("AppPrimary"))
                }
            }
            .onAppear {
                if let entry {
                    title = entry.title
                    description = entry.description
                    selectedEmoji = entry.iconEmoji
                    date = entry.date
                    selectedMood = entry.moodTag
                } else {
                    selectedEmoji = store.preferredIconSet.first ?? "📸"
                }
            }
            .shake(trigger: shakeTrigger)
        }
        .preferredColorScheme(.dark)
    }

    private func moodChip(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            FeedbackHelper.tap()
            action()
        } label: {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(selected ? Color("AppBackground") : Color("AppTextPrimary"))
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(Capsule().fill(selected ? Color("AppPrimary") : Color("AppSurface")))
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func formField(title: String, text: Binding<String>, placeholder: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundStyle(Color("AppTextPrimary"))

            TextField("", text: text, prompt: Text(placeholder).foregroundColor(Color("AppTextSecondary")))
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color("AppSurface"))
                )
                .foregroundStyle(Color("AppTextPrimary"))
                .tint(Color("AppPrimary"))
        }
    }

    private func save() {
        KeyboardDismiss.hide()
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            shakeTrigger += 1
            FeedbackHelper.delete()
            return
        }

        let saved = MemoryEntry(
            id: entry?.id ?? UUID(),
            title: trimmed,
            date: date,
            iconEmoji: selectedEmoji,
            description: description.trimmingCharacters(in: .whitespacesAndNewlines),
            moodTag: selectedMood,
            isPinned: entry?.isPinned ?? false,
            isArchived: entry?.isArchived ?? false,
            lastOpenedAt: entry?.lastOpenedAt
        )
        onSave(saved)
        dismiss()
    }
}
