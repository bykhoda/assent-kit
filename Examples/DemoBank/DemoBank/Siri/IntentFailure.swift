import AssentKit
import Foundation

struct IntentFailure: Error, CustomLocalizedStringResourceConvertible {
    let error: AssentError

    var localizedStringResource: LocalizedStringResource {
        "\(error.text)"
    }
}
