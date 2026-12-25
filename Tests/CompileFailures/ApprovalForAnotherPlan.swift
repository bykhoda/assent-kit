// error: cannot convert value of type 'Approval<String>' to expected argument type 'Approval<Int>'
import AssentKit

func transfer(_ approval: consuming Approval<Int>) {}

func reuse(_ approval: consuming Approval<String>) {
    transfer(approval)
}
