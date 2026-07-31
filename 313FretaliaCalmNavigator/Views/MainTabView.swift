import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var store: AppDataStore
    @State private var selectedTab: AppTab = .mosaic
    @State private var showReminder = false

    var body: some View {
        ZStack(alignment: .top) {
            Group {
                switch selectedTab {
                case .mosaic:
                    MosaicListView()
                case .captions:
                    CaptionsListView(selectedTab: $selectedTab)
                case .stats:
                    StatsView()
                case .settings:
                    SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            VStack(spacing: 8) {
                if let achievement = store.newlyUnlockedAchievement {
                    AchievementBanner(achievement: achievement) {
                        store.dismissAchievementBanner()
                    }
                }

                if showReminder {
                    DailyReminderBanner {
                        selectedTab = .mosaic
                        showReminder = false
                        store.dismissDailyReminder()
                    } onDismiss: {
                        showReminder = false
                        store.dismissDailyReminder()
                    }
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .frame(maxWidth: .infinity, alignment: .top)
            .zIndex(100)
        }
        .safeAreaInset(edge: .bottom) {
            CustomTabBar(selectedTab: $selectedTab) { _ in
                KeyboardDismiss.hide()
            }
        }
        .onAppear {
            refreshReminder()
        }
        .onChange(of: store.dailyReminderEnabled) { _ in
            refreshReminder()
        }
        .onChange(of: store.lastActivityDate) { _ in
            if !store.shouldShowDailyReminder {
                showReminder = false
            }
        }
        .onChange(of: selectedTab) { _ in
            KeyboardDismiss.hide()
        }
    }

    private func refreshReminder() {
        showReminder = store.shouldShowDailyReminder && store.hasSeenOnboarding
    }
}
