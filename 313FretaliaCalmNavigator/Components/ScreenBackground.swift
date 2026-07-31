import SwiftUI

struct ScreenBackground<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                Color("AppBackground")
                    .overlay {
                        Image("HeroBackground")
                            .resizable()
                            .scaledToFill()
                            .opacity(0.55)
                    }
                    .overlay {
                        LinearGradient(
                            colors: [
                                Color("AppBackground").opacity(0.35),
                                Color("AppBackground").opacity(0.15),
                                Color("AppBackground").opacity(0.55)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    }
                    .clipped()
                    .ignoresSafeArea()
            }
    }
}
