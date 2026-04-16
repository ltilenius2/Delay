import WidgetKit
import SwiftUI

@main
struct DelayWidgetBundle: WidgetBundle {
    var body: some Widget {
        DelayStreakWidget()
        DailyGoalWidget()
        TimeSavedWidget()
    }
}
