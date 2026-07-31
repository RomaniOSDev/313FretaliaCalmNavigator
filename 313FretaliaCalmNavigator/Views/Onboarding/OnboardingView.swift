import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var store: AppDataStore
    @State private var currentPage = 0

    private let pages: [(title: String, subtitle: String, shapes: Int)] = [
        ("Get Started", "Discover how to organize your media easily.", 0),
        ("Create Collages", "Learn to assemble images with notes for better memory recall.", 1),
        ("Start Organizing", "Begin by creating your first collage today.", 2)
    ]

    var body: some View {
        ScreenBackground {
            VStack(spacing: 0) {
                TabView(selection: $currentPage) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                        onboardingPage(title: page.title, subtitle: page.subtitle, shapeStyle: page.shapes)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.spring(response: 0.55, dampingFraction: 0.78), value: currentPage)

                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Capsule()
                            .fill(index == currentPage ? Color("AppPrimary") : Color("AppTextSecondary").opacity(0.4))
                            .frame(width: index == currentPage ? 24 : 8, height: 8)
                            .animation(.spring(response: 0.4, dampingFraction: 0.75), value: currentPage)
                    }
                }
                .padding(.bottom, 32)

                Button {
                    FeedbackHelper.tap()
                    if currentPage < pages.count - 1 {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.78)) {
                            currentPage += 1
                        }
                    } else {
                        FeedbackHelper.save()
                        store.completeOnboarding()
                    }
                } label: {
                    Text(currentPage < pages.count - 1 ? "Next" : "Get Started")
                        .font(.headline)
                        .foregroundStyle(Color("AppBackground"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(
                                    LinearGradient(
                                        colors: [Color("AppPrimary"), Color("AppAccent")],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .shadow(color: Color("AppPrimary").opacity(0.45), radius: 10, y: 5)
                        )
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 48)
            }
        }
    }

    @ViewBuilder
    private func onboardingPage(title: String, subtitle: String, shapeStyle: Int) -> some View {
        VStack(spacing: 32) {
            Spacer()

            ShapeIllustration(style: shapeStyle)
                .frame(height: 220)
                .padding(.horizontal, 40)

            VStack(spacing: 14) {
                Text(title)
                    .font(.largeTitle.bold())
                    .foregroundStyle(Color("AppTextPrimary"))
                    .multilineTextAlignment(.center)

                Text(subtitle)
                    .font(.body)
                    .foregroundStyle(Color("AppTextSecondary"))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }

            Spacer()
            Spacer()
        }
    }
}

private struct ShapeIllustration: View {
    let style: Int
    @State private var animate = false

    var body: some View {
        ZStack {
            switch style {
            case 0:
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color("AppPrimary").opacity(0.25))
                    .frame(width: 140, height: 140)
                    .rotationEffect(.degrees(animate ? 8 : -8))
                    .offset(x: animate ? 20 : -20, y: animate ? -10 : 10)

                Circle()
                    .fill(Color("AppAccent").opacity(0.35))
                    .frame(width: 90, height: 90)
                    .offset(x: animate ? -30 : 30, y: animate ? 30 : -20)

                RoundedRectangle(cornerRadius: 16)
                    .fill(Color("AppSurface"))
                    .frame(width: 100, height: 100)
                    .shadow(color: Color("AppPrimary").opacity(0.3), radius: 12, y: 6)
                    .scaleEffect(animate ? 1.05 : 0.95)

            case 1:
                ForEach(0..<3, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color("AppSurface"))
                        .frame(width: 80, height: 80)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color("AppPrimary").opacity(0.4), lineWidth: 2)
                        )
                        .offset(
                            x: CGFloat(i - 1) * (animate ? 55 : 45),
                            y: CGFloat(i) * (animate ? -15 : 10)
                        )
                        .rotationEffect(.degrees(Double(i - 1) * (animate ? 12 : -8)))
                }

                Circle()
                    .fill(Color("AppPrimary").opacity(0.2))
                    .frame(width: 160, height: 160)

            default:
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [Color("AppPrimary"), Color("AppAccent")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: animate ? 180 : 140, height: 50)

                RoundedRectangle(cornerRadius: 20)
                    .fill(Color("AppSurface"))
                    .frame(width: 120, height: 120)
                    .offset(y: animate ? -40 : -30)
                    .shadow(color: .black.opacity(0.25), radius: 10, y: 5)

                Circle()
                    .fill(Color("AppAccent").opacity(0.4))
                    .frame(width: 60, height: 60)
                    .offset(x: animate ? 60 : 50, y: animate ? 40 : 30)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.9, dampingFraction: 0.55).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }
}
