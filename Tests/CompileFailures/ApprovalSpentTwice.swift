// error: 'approval' consumed more than once
import AssentKit

func spend(_ approval: consuming Approval<String>) {}

func payTwice(_ approval: consuming Approval<String>) {
    spend(approval)
    spend(approval)
}
