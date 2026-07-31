import SwiftUI

struct FloatingActionButton: View {
    var action: () -> Void

    var body: some View {
        Button {
            FeedbackHelper.tap()
            action()
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Color("AppBackground"))
                .frame(width: 58, height: 58)
                .background(
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color("AppPrimary"), Color("AppAccent")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: Color("AppPrimary").opacity(0.55), radius: 10, y: 5)
                )
        }
        .buttonStyle(.plain)
    }
}
