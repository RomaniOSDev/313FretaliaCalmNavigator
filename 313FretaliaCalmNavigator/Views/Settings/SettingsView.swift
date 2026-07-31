import SwiftUI
import StoreKit
import UIKit

struct SettingsView: View {
    @EnvironmentObject var store: AppDataStore
    @State private var showResetAlert = false
    @State private var customEmojiDrafts: [String] = []

    var body: some View {
        NavigationStack {
            ScreenBackground {
                ScrollView {
                    VStack(spacing: 16) {
                        statsCard
                        feedbackCard
                        reminderCard
                        emojiPackCard

                        settingsRow(icon: "star.fill", title: "Rate Us") {
                            requestReview()
                        }

                        settingsRow(icon: "hand.raised.fill", title: "Privacy Policy") {
                            openURL(AppLink.privacy)
                        }

                        settingsRow(icon: "questionmark.circle.fill", title: "Support") {
                            openURL(AppLink.support)
                        }

                        Button {
                            FeedbackHelper.tap()
                            showResetAlert = true
                        } label: {
                            HStack {
                                Image(systemName: "trash.fill")
                                    .foregroundStyle(.red)
                                    .frame(width: 28)

                                Text("Reset All Data")
                                    .foregroundStyle(.red)
                                    .font(.body.weight(.medium))

                                Spacer()
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color("AppSurface"))
                                    .shadow(color: .black.opacity(0.15), radius: 6, y: 3)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(16)
                    .padding(.bottom, 32)
                }
                .scrollDismissesKeyboard(.interactively)
                .dismissKeyboardOnTap()
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .alert("Reset All Data?", isPresented: $showResetAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Reset", role: .destructive) {
                    FeedbackHelper.delete()
                    AppDataStore.resetAllData()
                }
            } message: {
                Text("This will permanently delete all collages, captions, favourites, and achievements.")
            }
            .onAppear {
                customEmojiDrafts = store.preferredIconSet
            }
            .onChange(of: store.preferredIconSet) { icons in
                customEmojiDrafts = icons
            }
        }
    }

    private var statsCard: some View {
        GradientCard {
            VStack(spacing: 16) {
                Text("Your Stats")
                    .font(.headline)
                    .foregroundStyle(Color("AppTextPrimary"))
                    .frame(maxWidth: .infinity, alignment: .leading)

                HStack(spacing: 0) {
                    statItem(value: store.entries.count, label: "Entries")
                    Divider().frame(height: 40).background(Color("AppTextSecondary").opacity(0.3))
                    statItem(value: store.captions.count, label: "Captions")
                    Divider().frame(height: 40).background(Color("AppTextSecondary").opacity(0.3))
                    statItem(value: store.streakDays, label: "Streak")
                }
            }
        }
    }

    private var feedbackCard: some View {
        GradientCard {
            VStack(alignment: .leading, spacing: 4) {
                Text("Feedback")
                    .font(.headline)
                    .foregroundStyle(Color("AppTextPrimary"))
                    .padding(.bottom, 8)

                Toggle(isOn: $store.soundEnabled) {
                    Label(
                        "Sound Effects",
                        systemImage: store.soundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill"
                    )
                }
                .tint(Color("AppPrimary"))
                .foregroundStyle(Color("AppTextPrimary"))
                .onChange(of: store.soundEnabled) { _ in
                    if store.hapticEnabled {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    }
                }

                Divider()
                    .background(Color("AppTextSecondary").opacity(0.3))
                    .padding(.vertical, 4)

                Toggle(isOn: $store.hapticEnabled) {
                    Label(
                        "Haptic Feedback",
                        systemImage: store.hapticEnabled ? "iphone.radiowaves.left.and.right" : "iphone.slash"
                    )
                }
                .tint(Color("AppPrimary"))
                .foregroundStyle(Color("AppTextPrimary"))
                .onChange(of: store.hapticEnabled) { enabled in
                    if enabled {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    }
                }

                Text("Sound off mutes every system click in the app. Haptics only affect vibration.")
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))
                    .padding(.top, 8)
            }
        }
    }

    private var reminderCard: some View {
        GradientCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Daily Nudge")
                    .font(.headline)
                    .foregroundStyle(Color("AppTextPrimary"))

                Toggle(isOn: $store.dailyReminderEnabled) {
                    Label("In-app reminder", systemImage: "bell.fill")
                }
                .tint(Color("AppPrimary"))
                .foregroundStyle(Color("AppTextPrimary"))

                Text("Shows a gentle banner when you haven’t done much today. No system notifications.")
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))
            }
        }
    }

    private var emojiPackCard: some View {
        GradientCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Emoji Packs")
                    .font(.headline)
                    .foregroundStyle(Color("AppTextPrimary"))

                Text("Choose a preset or edit icons used in the collage editor.")
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(EmojiPack.allCases) { pack in
                            Button {
                                FeedbackHelper.tap()
                                store.applyEmojiPack(pack)
                                customEmojiDrafts = pack.icons
                            } label: {
                                VStack(spacing: 6) {
                                    Text(pack.icons.prefix(4).joined())
                                        .font(.caption)
                                    Text(pack.title)
                                        .font(.caption2.weight(.semibold))
                                }
                                .foregroundStyle(
                                    store.selectedEmojiPack == pack.rawValue
                                        ? Color("AppBackground")
                                        : Color("AppTextPrimary")
                                )
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(
                                            store.selectedEmojiPack == pack.rawValue
                                                ? Color("AppPrimary")
                                                : Color("AppBackground").opacity(0.5)
                                        )
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 8) {
                    ForEach(customEmojiDrafts.indices, id: \.self) { index in
                        TextField("", text: Binding(
                            get: {
                                customEmojiDrafts.indices.contains(index) ? customEmojiDrafts[index] : ""
                            },
                            set: { newValue in
                                guard customEmojiDrafts.indices.contains(index) else { return }
                                customEmojiDrafts[index] = newValue
                                store.updateCustomIcon(at: index, emoji: newValue)
                            }
                        ))
                        .multilineTextAlignment(.center)
                        .padding(10)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color("AppBackground").opacity(0.55)))
                        .foregroundStyle(Color("AppTextPrimary"))
                    }
                }
            }
        }
    }

    private func statItem(value: Int, label: String) -> some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(.title2.bold())
                .foregroundStyle(Color("AppPrimary"))
            Text(label)
                .font(.caption)
                .foregroundStyle(Color("AppTextSecondary"))
        }
        .frame(maxWidth: .infinity)
    }

    private func settingsRow(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button {
            FeedbackHelper.tap()
            action()
        } label: {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(Color("AppPrimary"))
                    .frame(width: 28)

                Text(title)
                    .foregroundStyle(Color("AppTextPrimary"))
                    .font(.body)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color("AppSurface"))
                    .shadow(color: .black.opacity(0.15), radius: 6, y: 3)
            )
        }
        .buttonStyle(.plain)
    }

    private func requestReview() {
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: scene)
        }
    }

    private func openURL(_ url: URL) {
        UIApplication.shared.open(url)
    }
}
