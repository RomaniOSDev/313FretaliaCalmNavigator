import SwiftUI

struct SuccessCheck: View {
    @Binding var isShowing: Bool
    var message: String = "Saved!"

    var body: some View {
        if isShowing {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color("AppPrimary"), Color("AppAccent")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 72, height: 72)
                        .shadow(color: Color("AppPrimary").opacity(0.5), radius: 12, y: 4)

                    Image(systemName: "checkmark")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(Color("AppBackground"))
                }

                Text(message)
                    .font(.headline)
                    .foregroundStyle(Color("AppTextPrimary"))
            }
            .padding(28)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color("AppSurface"))
                    .shadow(color: .black.opacity(0.35), radius: 20, y: 8)
            )
            .transition(.scale.combined(with: .opacity))
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        isShowing = false
                    }
                }
            }
        }
    }
}

struct SuccessCheckOverlay: ViewModifier {
    @Binding var isShowing: Bool
    var message: String

    func body(content: Content) -> some View {
        ZStack {
            content
            if isShowing {
                Color.black.opacity(0.45)
                    .ignoresSafeArea()
                    .transition(.opacity)

                SuccessCheck(isShowing: $isShowing, message: message)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.75), value: isShowing)
    }
}

extension View {
    func successCheckOverlay(isShowing: Binding<Bool>, message: String = "Saved!") -> some View {
        modifier(SuccessCheckOverlay(isShowing: isShowing, message: message))
    }
}
