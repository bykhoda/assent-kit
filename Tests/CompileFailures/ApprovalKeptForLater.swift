// error: struct 'Drawer' has non-Copyable type 'Approval<String>'
import AssentKit

struct Drawer: Copyable {
    let approval: Approval<String>
}
