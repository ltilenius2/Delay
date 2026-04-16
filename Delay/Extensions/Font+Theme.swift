import SwiftUI

// MARK: - Delay Type Scale (Dynamic Type)
//
// Built on Apple's TextStyles so every label scales with the user's
// preferred text size. Serif is reserved for Display and Title to
// create a clear "hero" tier; everything else uses SF Pro.

extension Font {
    // Display — serif hero (Large Title, 34pt default)
    static let delayDisplay = Font.system(.largeTitle, design: .serif, weight: .bold)

    // Alias so callsites can use either name
    static let delayLargeTitle = delayDisplay

    // Title — serif (Title, 28pt default)
    static let delayTitle = Font.system(.title, design: .serif, weight: .semibold)

    // Title 2 (22pt default)
    static let delayTitle2 = Font.system(.title2)

    // Title 3 (20pt default)
    static let delayTitle3 = Font.system(.title3)

    // Headline — semibold emphasis (17pt default)
    static let delayHeadline = Font.system(.headline)

    // Body — primary reading text (17pt default)
    static let delayBody = Font.system(.body)

    // Callout (16pt default)
    static let delayCallout = Font.system(.callout)

    // Subheadline (15pt default)
    static let delaySubheadline = Font.system(.subheadline)

    // Footnote (13pt default)
    static let delayFootnote = Font.system(.footnote)

    // Caption (13pt default — promoted from .caption to .footnote)
    static let delayCaption = Font.system(.footnote)

    // Caption 2 (12pt default — promoted from .caption2 to .caption)
    static let delayCaptionSmall = Font.system(.caption)

    // MARK: - Semantic Styles

    // Brand wordmark in navigation headers
    static let delayBrand = Font.system(.headline, design: .serif)

    // Card section labels ("SCREEN TIME", "STREAK", etc.)
    static let delayCardLabel = Font.system(.subheadline, weight: .semibold)
}
