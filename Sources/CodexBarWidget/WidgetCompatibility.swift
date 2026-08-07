import SwiftUI
import WidgetKit

private struct WidgetUsageShowsUsedKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var widgetUsageShowsUsed: Bool {
        get { self[WidgetUsageShowsUsedKey.self] }
        set { self[WidgetUsageShowsUsedKey.self] = newValue }
    }
}

extension View {
    /// Uses the macOS 14 widget container API while keeping a plain background fallback.
    @ViewBuilder
    func codexBarWidgetContainerBackground<Background: View>(
        @ViewBuilder _ background: () -> Background)
        -> some View
    {
        if #available(macOS 14, *) {
            self.containerBackground(for: .widget, content: background)
        } else {
            self.background(background())
        }
    }

    func codexBarWidgetContainerBackground() -> some View {
        self.codexBarWidgetContainerBackground {
            Rectangle().fill(.fill.tertiary)
        }
    }
}
