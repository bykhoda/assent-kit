extension TransferPlan {
    var recipientText: String {
        switch recipient {
        case let .contact(name):
            name
        case .stranger:
            account.text
        }
    }
}
