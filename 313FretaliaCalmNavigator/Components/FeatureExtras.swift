import SwiftUI

struct ReflectionEditorCard: View {
    @EnvironmentObject var store: AppDataStore
    @State private var text = ""
    @State private var linkedId: UUID?
    @State private var savedFlash = false

    var body: some View {
        GradientCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "text.quote")
                        .foregroundStyle(Color("AppPrimary"))
                    Text("Daily Reflection")
                        .font(.headline)
                        .foregroundStyle(Color("AppTextPrimary"))
                    Spacer()
                    if savedFlash {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(Color("AppPrimary"))
                    }
                }

                Text("One sentence for today. Optionally link a collage.")
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))

                TextField("", text: $text, prompt: Text("Today I noticed…").foregroundColor(Color("AppTextSecondary")))
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color("AppBackground").opacity(0.55)))
                    .foregroundStyle(Color("AppTextPrimary"))

                if !store.entries.filter({ !$0.isArchived }).isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            linkChip(title: "No link", selected: linkedId == nil) {
                                linkedId = nil
                            }
                            ForEach(store.entries.filter { !$0.isArchived }.prefix(8)) { entry in
                                linkChip(title: "\(entry.iconEmoji) \(entry.title)", selected: linkedId == entry.id) {
                                    linkedId = entry.id
                                }
                            }
                        }
                    }
                }

    Button {
                    FeedbackHelper.tap()
                    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !trimmed.isEmpty else {
                        FeedbackHelper.delete()
                        return
                    }
                    store.saveTodaysReflection(text: trimmed, linkedEntryId: linkedId)
                    FeedbackHelper.save()
                    withAnimation { savedFlash = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        withAnimation { savedFlash = false }
                    }
                } label: {
                    Text(store.todaysReflection == nil ? "Save Reflection" : "Update Reflection")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color("AppBackground"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color("AppPrimary"))
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .onAppear {
            if let existing = store.todaysReflection {
                text = existing.text
                linkedId = existing.linkedEntryId
            }
        }
    }

    private func linkChip(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            FeedbackHelper.tap()
            action()
        } label: {
            Text(title)
                .font(.caption)
                .lineLimit(1)
                .foregroundStyle(selected ? Color("AppBackground") : Color("AppTextPrimary"))
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(selected ? Color("AppPrimary") : Color("AppBackground").opacity(0.55))
                )
        }
        .buttonStyle(.plain)
    }
}

struct DailyReminderBanner: View {
    var onOpenMosaic: () -> Void
    var onDismiss: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "bell.fill")
                .foregroundStyle(Color("AppPrimary"))

            VStack(alignment: .leading, spacing: 2) {
                Text("Gentle nudge")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color("AppTextPrimary"))
                Text("Open a collage or write today’s reflection.")
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))
            }

            Spacer()

            Button("Open") {
                FeedbackHelper.tap()
                onOpenMosaic()
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(Color("AppBackground"))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Capsule().fill(Color("AppPrimary")))

            Button {
                FeedbackHelper.tap()
                onDismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color("AppSurface"))
                .shadow(color: .black.opacity(0.3), radius: 10, y: 4)
        )
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }
}

struct StreakHeatmapView: View {
    @EnvironmentObject var store: AppDataStore

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    var body: some View {
        let days = store.heatmapDays(last: 84)
        LazyVGrid(columns: columns, spacing: 4) {
            ForEach(days, id: \.self) { day in
                let count = store.activityCount(on: day)
                RoundedRectangle(cornerRadius: 3)
                    .fill(heatColor(count))
                    .frame(height: 14)
                    .accessibilityLabel("\(AppDataStore.dayKey(for: day)): \(count) actions")
            }
        }
    }

    private func heatColor(_ count: Int) -> Color {
        switch count {
        case 0: return Color("AppBackground").opacity(0.55)
        case 1: return Color("AppPrimary").opacity(0.25)
        case 2...3: return Color("AppPrimary").opacity(0.5)
        case 4...6: return Color("AppPrimary").opacity(0.75)
        default: return Color("AppPrimary")
        }
    }
}
