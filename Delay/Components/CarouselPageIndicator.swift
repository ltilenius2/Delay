import SwiftUI

struct CarouselPageIndicator: View {
    let currentPage: Int
    let pageCount: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<pageCount, id: \.self) { index in
                Capsule()
                    .fill(index == currentPage ? DelayTheme.Colors.primary : DelayTheme.Colors.textTertiary.opacity(0.4))
                    .frame(
                        width: index == currentPage ? 24 : 8,
                        height: 8
                    )
                    .animation(.easeInOut(duration: 0.25), value: currentPage)
            }
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        CarouselPageIndicator(currentPage: 0, pageCount: 3)
        CarouselPageIndicator(currentPage: 1, pageCount: 3)
        CarouselPageIndicator(currentPage: 2, pageCount: 3)
    }
}
