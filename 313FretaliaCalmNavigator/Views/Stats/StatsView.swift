import Charts
import SwiftUI

struct StatsView: View {
    @EnvironmentObject var store: AppDataStore

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private var contentSlices: [StatSlice] {
        [
            StatSlice(label: "Collages", value: store.entries.count, color: Color("AppPrimary")),
            StatSlice(label: "Captions", value: store.captions.count, color: Color("AppAccent")),
            StatSlice(label: "Favourites", value: store.favouriteCollections.count, color: Color("AppPrimary").opacity(0.55))
        ]
    }

    private var monthlyBars: [MonthBar] {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"

        var counts: [Date: Int] = [:]
        for entry in store.entries {
            let comps = calendar.dateComponents([.year, .month], from: entry.date)
            if let month = calendar.date(from: comps) {
                counts[month, default: 0] += 1
            }
        }
        for caption in store.captions {
            let comps = calendar.dateComponents([.year, .month], from: caption.date)
            if let month = calendar.date(from: comps) {
                counts[month, default: 0] += 1
            }
        }

        let now = Date()
        return (0..<6).reversed().compactMap { offset -> MonthBar? in
            guard let month = calendar.date(byAdding: .month, value: -offset, to: now) else { return nil }
            let comps = calendar.dateComponents([.year, .month], from: month)
            guard let key = calendar.date(from: comps) else { return nil }
            return MonthBar(label: formatter.string(from: key), value: counts[key] ?? 0, month: key)
        }
    }

    private var moodSlices: [StatSlice] {
        MoodTag.allCases.map { mood in
            StatSlice(
                label: mood.title,
                value: store.entries.filter { $0.moodTag == mood }.count,
                color: Color("AppPrimary").opacity(mood == .calm ? 1 : mood == .joy ? 0.8 : mood == .nostalgia ? 0.6 : mood == .energy ? 0.45 : 0.3)
            )
        }.filter { $0.value > 0 }
    }

    private var captionsPerCollage: [StatSlice] {
        store.entries.prefix(6).map { entry in
            StatSlice(
                label: entry.title.isEmpty ? entry.iconEmoji : String(entry.title.prefix(10)),
                value: store.captions(for: entry.id).count,
                color: Color("AppPrimary")
            )
        }
    }

    var body: some View {
        NavigationStack {
            ScreenBackground {
                ScrollView {
                    VStack(spacing: 18) {
                        overviewCards
                        heatmapCard
                        contentChartCard
                        moodChartCard
                        timelineChartCard
                        captionsChartCard
                        achievementsSection
                    }
                    .padding(16)
                    .padding(.bottom, 32)
                }
                .scrollDismissesKeyboard(.interactively)
                .dismissKeyboardOnTap()
            }
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    private var overviewCards: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            metricTile(title: "Collages", value: "\(store.entries.count)", icon: "square.grid.3x3.fill")
            metricTile(title: "Captions", value: "\(store.captions.count)", icon: "text.bubble.fill")
            metricTile(title: "Streak", value: "\(store.streakDays)d", icon: "flame.fill")
            metricTile(title: "Minutes", value: "\(store.totalMinutesUsed)", icon: "clock.fill")
        }
    }

    private func metricTile(title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(Color("AppPrimary"))
            Text(value)
                .font(.title.bold())
                .foregroundStyle(Color("AppTextPrimary"))
            Text(title)
                .font(.caption)
                .foregroundStyle(Color("AppTextSecondary"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color("AppSurface"))
                .shadow(color: .black.opacity(0.2), radius: 6, y: 3)
        )
    }

    private var heatmapCard: some View {
        GradientCard {
            VStack(alignment: .leading, spacing: 14) {
                chartTitle("Activity Heatmap", icon: "calendar")
                Text("Last 12 weeks of actions in the app.")
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))
                StreakHeatmapView()
            }
        }
    }

    private var contentChartCard: some View {
        GradientCard {
            VStack(alignment: .leading, spacing: 14) {
                chartTitle("Content Mix", icon: "chart.pie.fill")

                if store.entries.isEmpty && store.captions.isEmpty {
                    emptyChartHint("Create collages and captions to see your content mix.")
                } else {
                    Chart(contentSlices) { slice in
                        BarMark(
                            x: .value("Type", slice.label),
                            y: .value("Count", slice.value)
                        )
                        .foregroundStyle(slice.color)
                        .cornerRadius(8)
                    }
                    .frame(height: 180)

                    HStack(spacing: 14) {
                        ForEach(contentSlices) { slice in
                            legendDot(color: slice.color, label: "\(slice.label) · \(slice.value)")
                        }
                    }
                }
            }
        }
    }

    private var moodChartCard: some View {
        GradientCard {
            VStack(alignment: .leading, spacing: 14) {
                chartTitle("Mood Mix", icon: "face.smiling")

                if moodSlices.isEmpty {
                    emptyChartHint("Tag collages with moods to see this chart.")
                } else {
                    Chart(moodSlices) { slice in
                        BarMark(
                            x: .value("Mood", slice.label),
                            y: .value("Count", slice.value)
                        )
                        .foregroundStyle(slice.color)
                        .cornerRadius(8)
                    }
                    .frame(height: 180)
                }
            }
        }
    }

    private var timelineChartCard: some View {
        GradientCard {
            VStack(alignment: .leading, spacing: 14) {
                chartTitle("Activity by Month", icon: "calendar")

                if store.entries.isEmpty && store.captions.isEmpty {
                    emptyChartHint("Your monthly activity will appear here.")
                } else {
                    Chart(monthlyBars) { bar in
                        BarMark(
                            x: .value("Month", bar.label),
                            y: .value("Items", bar.value)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color("AppPrimary"), Color("AppAccent")],
                                startPoint: .bottom,
                                endPoint: .top
                            )
                        )
                        .cornerRadius(6)
                    }
                    .frame(height: 180)
                    .chartYAxis {
                        AxisMarks(position: .leading)
                    }
                }
            }
        }
    }

    private var captionsChartCard: some View {
        GradientCard {
            VStack(alignment: .leading, spacing: 14) {
                chartTitle("Captions per Collage", icon: "text.alignleft")

                if store.entries.isEmpty {
                    emptyChartHint("Link captions to collages to compare coverage.")
                } else {
                    Chart(captionsPerCollage) { slice in
                        BarMark(
                            x: .value("Captions", slice.value),
                            y: .value("Collage", slice.label)
                        )
                        .foregroundStyle(Color("AppAccent"))
                        .cornerRadius(6)
                    }
                    .frame(height: max(140, CGFloat(captionsPerCollage.count) * 36))
                }
            }
        }
    }

    private var achievementsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Achievements")
                    .font(.headline)
                    .foregroundStyle(Color("AppTextPrimary"))
                Spacer()
                Text("\(store.unlockedAchievements.count)/\(AchievementDefinition.all.count)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color("AppPrimary"))
            }

            ProgressView(
                value: Double(store.unlockedAchievements.count),
                total: Double(max(AchievementDefinition.all.count, 1))
            )
            .tint(Color("AppPrimary"))

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(AchievementDefinition.all) { achievement in
                    AchievementBadgeCard(
                        achievement: achievement,
                        isUnlocked: store.achievementsUnlocked.contains(achievement.id)
                    )
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color("AppSurface"))
                .shadow(color: .black.opacity(0.2), radius: 6, y: 3)
        )
    }

    private func chartTitle(_ title: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundStyle(Color("AppPrimary"))
            Text(title)
                .font(.headline)
                .foregroundStyle(Color("AppTextPrimary"))
        }
    }

    private func emptyChartHint(_ text: String) -> some View {
        Text(text)
            .font(.subheadline)
            .foregroundStyle(Color("AppTextSecondary"))
            .frame(maxWidth: .infinity, minHeight: 120, alignment: .center)
            .multilineTextAlignment(.center)
    }

    private func legendDot(color: Color, label: String) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(label)
                .font(.caption)
                .foregroundStyle(Color("AppTextSecondary"))
        }
    }
}

struct AchievementBadgeCard: View {
    let achievement: AchievementDefinition
    let isUnlocked: Bool

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(
                        isUnlocked
                            ? LinearGradient(
                                colors: [Color("AppPrimary"), Color("AppAccent")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            : LinearGradient(
                                colors: [Color("AppSurface"), Color("AppSurface")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                    )
                    .frame(width: 56, height: 56)

                if isUnlocked {
                    Text(achievement.emoji)
                        .font(.title2)
                } else {
                    Image(systemName: "lock.fill")
                        .foregroundStyle(Color("AppTextSecondary"))
                }
            }

            Text(achievement.title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isUnlocked ? Color("AppTextPrimary") : Color("AppTextSecondary"))
                .multilineTextAlignment(.center)
                .lineLimit(2)

            Text(achievement.description)
                .font(.caption2)
                .foregroundStyle(Color("AppTextSecondary"))
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 150)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color("AppSurface"))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            isUnlocked ? Color("AppPrimary").opacity(0.4) : Color.clear,
                            lineWidth: 1.5
                        )
                )
                .shadow(color: .black.opacity(isUnlocked ? 0.25 : 0.12), radius: 6, y: 3)
        )
        .opacity(isUnlocked ? 1 : 0.65)
    }
}

private struct StatSlice: Identifiable {
    let id: String
    let label: String
    let value: Int
    let color: Color

    init(label: String, value: Int, color: Color) {
        self.id = label
        self.label = label
        self.value = value
        self.color = color
    }
}

private struct MonthBar: Identifiable {
    let id: String
    let label: String
    let value: Int
    let month: Date

    init(label: String, value: Int, month: Date) {
        self.id = label + String(month.timeIntervalSince1970)
        self.label = label
        self.value = value
        self.month = month
    }
}
