import SwiftUI

struct CompareMosaicsView: View {
    @EnvironmentObject var store: AppDataStore
    @Environment(\.dismiss) private var dismiss

    @State private var leftId: UUID?
    @State private var rightId: UUID?
    @State private var preference: Preference = .unset
    @State private var note = ""
    @State private var pinPreferred = true
    @State private var shakeTrigger = 0
    @State private var showSaved = false

    private enum Preference: Equatable {
        case unset
        case left
        case right
        case equal
    }

    private var candidates: [MemoryEntry] {
        store.entries.filter { !$0.isArchived }
    }

    private var leftEntry: MemoryEntry? {
        guard let leftId else { return nil }
        return store.entry(for: leftId)
    }

    private var rightEntry: MemoryEntry? {
        guard let rightId else { return nil }
        return store.entry(for: rightId)
    }

    private var canComplete: Bool {
        guard let left = leftEntry, let right = rightEntry else { return false }
        return left.id != right.id
    }

    var body: some View {
        NavigationStack {
            ScreenBackground {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        stepLabel("1", title: "Choose two collages")

                        collagePicker(title: "Left", selection: $leftId, excluding: rightId)
                        collagePicker(title: "Right", selection: $rightId, excluding: leftId)

                        if canComplete, let left = leftEntry, let right = rightEntry {
                            HStack(alignment: .top, spacing: 12) {
                                compareCard(left, side: "Left")
                                compareCard(right, side: "Right")
                            }

                            differencesCard(left: left, right: right)

                            stepLabel("2", title: "Which one resonates more?")

                            HStack(spacing: 8) {
                                preferButton(label: "Left", selected: preference == .left) {
                                    preference = .left
                                }
                                preferButton(label: "Right", selected: preference == .right) {
                                    preference = .right
                                }
                                preferButton(label: "Equal", selected: preference == .equal) {
                                    preference = .equal
                                }
                            }

                            Toggle(isOn: $pinPreferred) {
                                Text("Pin the chosen collage")
                                    .foregroundStyle(Color("AppTextPrimary"))
                            }
                            .tint(Color("AppPrimary"))
                            .disabled(preference != .left && preference != .right)

                            stepLabel("3", title: "Write what you noticed")

                            TextEditor(text: $note)
                                .frame(minHeight: 110)
                                .padding(10)
                                .scrollContentBackground(.hidden)
                                .background(RoundedRectangle(cornerRadius: 12).fill(Color("AppSurface")))
                                .foregroundStyle(Color("AppTextPrimary"))
                                .tint(Color("AppPrimary"))

                            Text("Example: The left feels calmer, the right is louder and more recent.")
                                .font(.caption)
                                .foregroundStyle(Color("AppTextSecondary"))

                            Button {
                                saveComparison()
                            } label: {
                                Text("Save Comparison")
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
                        } else {
                            Text("Select two different collages to continue.")
                                .font(.subheadline)
                                .foregroundStyle(Color("AppTextSecondary"))
                                .padding(.top, 8)
                        }

                        if !store.compareInsights.isEmpty {
                            recentInsights
                        }
                    }
                    .padding(16)
                    .padding(.bottom, 24)
                }
                .scrollDismissesKeyboard(.interactively)
                .dismissKeyboardOnTap()
            }
            .navigationTitle("Compare")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        KeyboardDismiss.hide()
                        dismiss()
                    }
                    .foregroundStyle(Color("AppTextSecondary"))
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { KeyboardDismiss.hide() }
                        .foregroundStyle(Color("AppPrimary"))
                }
            }
            .onAppear {
                if leftId == nil { leftId = candidates.first?.id }
                if rightId == nil { rightId = candidates.dropFirst().first?.id }
            }
            .shake(trigger: shakeTrigger)
            .successCheckOverlay(isShowing: $showSaved, message: "Comparison Saved!")
            .onChange(of: showSaved) { showing in
                if !showing {
                    dismiss()
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var recentInsights: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Recent comparisons")
                .font(.headline)
                .foregroundStyle(Color("AppTextPrimary"))

            ForEach(store.compareInsights.prefix(3)) { insight in
                let leftTitle = store.entry(for: insight.leftEntryId)?.title ?? "Collage"
                let rightTitle = store.entry(for: insight.rightEntryId)?.title ?? "Collage"
                VStack(alignment: .leading, spacing: 6) {
                    Text("\(leftTitle)  vs  \(rightTitle)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color("AppTextPrimary"))
                        .lineLimit(1)
                    Text(insight.note)
                        .font(.caption)
                        .foregroundStyle(Color("AppTextSecondary"))
                        .lineLimit(3)
                    Text(insight.date, style: .date)
                        .font(.caption2)
                        .foregroundStyle(Color("AppPrimary"))
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color("AppSurface")))
            }
        }
    }

    private func stepLabel(_ number: String, title: String) -> some View {
        HStack(spacing: 8) {
            Text(number)
                .font(.caption.weight(.bold))
                .foregroundStyle(Color("AppBackground"))
                .frame(width: 22, height: 22)
                .background(Circle().fill(Color("AppPrimary")))
            Text(title)
                .font(.headline)
                .foregroundStyle(Color("AppTextPrimary"))
        }
    }

    private func collagePicker(title: String, selection: Binding<UUID?>, excluding: UUID?) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color("AppTextSecondary"))

            Menu {
                ForEach(candidates.filter { $0.id != excluding }) { entry in
                    Button("\(entry.iconEmoji) \(entry.title)") {
                        FeedbackHelper.tap()
                        selection.wrappedValue = entry.id
                        preference = .unset
                    }
                }
            } label: {
                HStack {
                    if let selected = candidates.first(where: { $0.id == selection.wrappedValue }) {
                        Text(selected.iconEmoji)
                        Text(selected.title)
                            .foregroundStyle(Color("AppTextPrimary"))
                            .lineLimit(1)
                    } else {
                        Text("Select collage")
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                    Spacer()
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption)
                        .foregroundStyle(Color("AppTextSecondary"))
                }
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color("AppSurface")))
            }
        }
    }

    private func compareCard(_ entry: MemoryEntry, side: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(side)
                .font(.caption2.weight(.bold))
                .foregroundStyle(Color("AppPrimary"))
            Text(entry.iconEmoji)
                .font(.largeTitle)
            Text(entry.title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color("AppTextPrimary"))
                .lineLimit(2)
            if let mood = entry.moodTag {
                Text("\(mood.emoji) \(mood.title)")
                    .font(.caption)
                    .foregroundStyle(Color("AppAccent"))
            }
            Text(entry.description.isEmpty ? "No description" : entry.description)
                .font(.caption)
                .foregroundStyle(Color("AppTextSecondary"))
                .lineLimit(5)
            Text("\(store.captions(for: entry.id).count) captions")
                .font(.caption2)
                .foregroundStyle(Color("AppTextSecondary"))
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color("AppSurface"))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(isPreferred(entry) ? Color("AppPrimary") : Color.clear, lineWidth: 2)
                )
        )
    }

    private func differencesCard(left: MemoryEntry, right: MemoryEntry) -> some View {
        let leftCaptions = store.captions(for: left.id).count
        let rightCaptions = store.captions(for: right.id).count
        let dayDiff = Calendar.current.dateComponents([.day], from: min(left.date, right.date), to: max(left.date, right.date)).day ?? 0

        return VStack(alignment: .leading, spacing: 8) {
            Text("Quick diff")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color("AppTextPrimary"))
            Text("• \(dayDiff) day\(dayDiff == 1 ? "" : "s") apart")
            Text("• Captions: \(leftCaptions) vs \(rightCaptions)")
            Text("• Moods: \(left.moodTag?.title ?? "None") vs \(right.moodTag?.title ?? "None")")
        }
        .font(.caption)
        .foregroundStyle(Color("AppTextSecondary"))
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color("AppSurface").opacity(0.9)))
    }

    private func preferButton(label: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            FeedbackHelper.tap()
            action()
        } label: {
            Text(label)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(selected ? Color("AppBackground") : Color("AppTextPrimary"))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(selected ? Color("AppPrimary") : Color("AppSurface"))
                )
        }
        .buttonStyle(.plain)
    }

    private func isPreferred(_ entry: MemoryEntry) -> Bool {
        switch preference {
        case .left: return entry.id == leftId
        case .right: return entry.id == rightId
        default: return false
        }
    }

    private func saveComparison() {
        KeyboardDismiss.hide()
        guard let leftId, let rightId, canComplete else {
            shakeTrigger += 1
            FeedbackHelper.delete()
            return
        }

        guard preference != .unset else {
            shakeTrigger += 1
            FeedbackHelper.delete()
            return
        }

        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            shakeTrigger += 1
            FeedbackHelper.delete()
            return
        }

        let preferred: UUID?
        switch preference {
        case .left: preferred = leftId
        case .right: preferred = rightId
        default: preferred = nil
        }

        let saved = store.saveCompareInsight(
            leftId: leftId,
            rightId: rightId,
            preferredId: preferred,
            note: trimmed,
            pinPreferred: pinPreferred && preferred != nil
        )

        guard saved != nil else {
            shakeTrigger += 1
            FeedbackHelper.delete()
            return
        }

        FeedbackHelper.success()
        showSaved = true
    }
}
