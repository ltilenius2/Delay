import SwiftUI

struct AppIconView: View {
    let size: CGFloat

    var inverted: Bool = false

    var body: some View {
        Image("Logo")
            .renderingMode(inverted ? .template : .original)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: size, height: size)
            .foregroundStyle(inverted ? .white : DelayTheme.Colors.textPrimary)
    }
}
