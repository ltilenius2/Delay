import SwiftUI

// MARK: - Delay Type Scale

extension Font {
    // Display — serif for warmth and personality
    static let delayDisplay = Font.system(size: 40, weight: .bold, design: .serif)

    // Title — serif
    static let delayTitle = Font.system(size: 28, weight: .semibold, design: .serif)

    // Headline — default (SF Pro)
    static let delayHeadline = Font.system(size: 17, weight: .semibold, design: .default)

    // Body — default (SF Pro)
    static let delayBody = Font.system(size: 17, weight: .regular, design: .default)

    // Caption
    static let delayCaption = Font.system(size: 13, weight: .medium, design: .default)

    // Caption small
    static let delayCaptionSmall = Font.system(size: 11, weight: .medium, design: .default)
}
