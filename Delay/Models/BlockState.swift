import Foundation

enum BlockState: Equatable {
    case unblocked
    case blocked
    case unlocking      // Camera is open
    case unlockSuccess  // Photo accepted
    case unlockDenied   // Photo rejected (future use)
}

enum FocusFlowPhase: Equatable {
    case goalEntry
    case lockScreen
    case camera
    case unlockSuccess
}
