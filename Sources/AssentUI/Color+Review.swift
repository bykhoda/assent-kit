#if canImport(SwiftUI)
import SwiftUI

extension Color {
    #if os(macOS)
    static let reviewCanvas = Color(nsColor: .windowBackgroundColor)
    static let reviewCard = Color(nsColor: .controlBackgroundColor)
    #else
    static let reviewCanvas = Color(uiColor: .systemGroupedBackground)
    static let reviewCard = Color(uiColor: .secondarySystemGroupedBackground)
    #endif
}
#endif
