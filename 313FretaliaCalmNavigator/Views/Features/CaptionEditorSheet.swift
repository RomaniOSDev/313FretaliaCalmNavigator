import SwiftUI

struct CaptionEditorSheet: View {
    @EnvironmentObject var store: AppDataStore
    @Environment(\.dismiss) private var dismiss

    var caption: Caption?
    var preselectedMediaId: UUID?
    var onSave: (Caption) -> Void

    @State private var text = ""
    @State private var date = Date()
    @State private var selectedMediaId: UUID?
    @State private var shakeTrigger = 0

    private var isEditing: Bool { caption != nil }

    var body: some View {
        NavigationStack {
            ScreenBackground {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Caption Text")
                                .font(.headline)
                                .foregroundStyle(Color("AppTextPrimary"))

                            TextEditor(text: $text)
                                .frame(minHeight: 120)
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
                            Text("Templates")
                                .font(.headline)
                                .foregroundStyle(Color("AppTextPrimary"))

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(CaptionTemplate.all, id: \.self) { template in
                                        Button {
                                            FeedbackHelper.tap()
                                            if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                                text = template + " "
                                            } else if !text.contains(template) {
                                                text += (text.hasSuffix(" ") || text.isEmpty ? "" : " ") + template + " "
                                            }
                                        } label: {
                                            Text(template)
                                                .font(.caption.weight(.semibold))
                                                .foregroundStyle(Color("AppTextPrimary"))
                                                .padding(.horizontal, 10)
                                                .padding(.vertical, 8)
                                                .background(Capsule().fill(Color("AppSurface")))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }

                        if !isEditing || preselectedMediaId == nil {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Link to Mosaic")
                                    .font(.headline)
                                    .foregroundStyle(Color("AppTextPrimary"))

                                let linkable = store.entries.filter { entry in
                                    !entry.isArchived || entry.id == selectedMediaId || entry.id == preselectedMediaId || entry.id == caption?.mediaId
                                }

                                if linkable.isEmpty {
                                    Text("Create a collage first to link captions.")
                                        .font(.subheadline)
                                        .foregroundStyle(Color("AppTextSecondary"))
                                } else {
                                    ForEach(linkable) { entry in
                                        Button {
                                            FeedbackHelper.tap()
                                            selectedMediaId = entry.id
                                        } label: {
                                            HStack {
                                                Text(entry.iconEmoji)
                                                    .font(.title2)
                                                VStack(alignment: .leading, spacing: 2) {
                                                    Text(entry.title)
                                                        .foregroundStyle(Color("AppTextPrimary"))
                                                    if entry.isArchived {
                                                        Text("Archived")
                                                            .font(.caption2)
                                                            .foregroundStyle(Color("AppTextSecondary"))
                                                    }
                                                }
                                                Spacer()
                                                if selectedMediaId == entry.id {
                                                    Image(systemName: "checkmark.circle.fill")
                                                        .foregroundStyle(Color("AppPrimary"))
                                                }
                                            }
                                            .padding(12)
                                            .background(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .fill(selectedMediaId == entry.id ? Color("AppPrimary").opacity(0.15) : Color("AppSurface"))
                                            )
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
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
            .navigationTitle(isEditing ? "Edit Caption" : "New Caption")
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
                if let caption {
                    text = caption.text
                    date = caption.date
                    selectedMediaId = caption.mediaId
                } else if let preselectedMediaId {
                    selectedMediaId = preselectedMediaId
                } else {
                    selectedMediaId = store.entries.first(where: { !$0.isArchived })?.id
                }
            }
            .shake(trigger: shakeTrigger)
        }
        .preferredColorScheme(.dark)
    }

    private func save() {
        KeyboardDismiss.hide()
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let mediaId = selectedMediaId ?? preselectedMediaId else {
            shakeTrigger += 1
            FeedbackHelper.delete()
            return
        }

        let saved = Caption(
            id: caption?.id ?? UUID(),
            text: trimmed,
            date: date,
            mediaId: mediaId
        )
        onSave(saved)
        dismiss()
    }
}
