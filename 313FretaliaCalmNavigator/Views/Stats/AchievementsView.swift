import SwiftUI

/// Legacy achievements-only screen kept for reference; Stats tab hosts the live UI.
struct AchievementsView: View {
    @EnvironmentObject var store: AppDataStore

    var body: some View {
        StatsView()
            .environmentObject(store)
    }
}
