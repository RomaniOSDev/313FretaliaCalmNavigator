import SwiftUI

struct CustomTabBar: View {
    @Binding var selectedTab: AppTab
    var onTabTap: (AppTab) -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { tab in
                Button {
                    FeedbackHelper.tap()
                    selectedTab = tab
                    onTabTap(tab)
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.iconName)
                            .font(.system(size: 20, weight: selectedTab == tab ? .bold : .regular))
                            .foregroundStyle(
                                selectedTab == tab ? Color("AppPrimary") : Color("AppTextSecondary")
                            )

                        Text(tab.title)
                            .font(.caption2.weight(selectedTab == tab ? .semibold : .regular))
                            .foregroundStyle(
                                selectedTab == tab ? Color("AppPrimary") : Color("AppTextSecondary")
                            )
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
        .padding(.bottom, 4)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color("AppSurface"))
                .shadow(color: .black.opacity(0.35), radius: 16, y: -4)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}
