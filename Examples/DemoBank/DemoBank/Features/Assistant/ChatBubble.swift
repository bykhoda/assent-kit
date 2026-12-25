import Foundation

struct ChatBubble: Hashable, Identifiable {
    enum Author: Hashable {
        case person
        case assistant
    }

    let id = UUID()
    let author: Author
    let text: String
}
