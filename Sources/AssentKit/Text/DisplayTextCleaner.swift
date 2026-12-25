struct DisplayTextCleaner {
    static let scalarLimit = 4_000
    static let markLimit = 4

    private(set) var removedHiddenCharacters = false
    private var scalars = String.UnicodeScalarView()
    private var endsWithSpace = true
    private var trailingMarks = 0

    mutating func append(_ raw: String) {
        for scalar in raw.unicodeScalars.prefix(Self.scalarLimit) {
            append(scalar)
        }
    }

    func text(limitedTo limit: Int) -> String {
        var text = String(scalars)
        while text.last?.isWhitespace == true {
            text.removeLast()
        }
        return text.count > limit ? text.prefix(limit - 1) + "…" : text
    }

    private mutating func append(_ scalar: Unicode.Scalar) {
        if scalar.properties.isWhitespace {
            appendSpace(scalar)
        } else if scalar.isHidden {
            removedHiddenCharacters = true
        } else if scalar.isCombiningMark {
            appendMark(scalar)
        } else {
            scalars.append(scalar)
            endsWithSpace = false
            trailingMarks = 0
        }
    }

    private mutating func appendSpace(_ scalar: Unicode.Scalar) {
        guard !endsWithSpace else {
            return
        }
        scalars.append(scalar.breaksLine ? " " : scalar)
        endsWithSpace = true
        trailingMarks = 0
    }

    private mutating func appendMark(_ scalar: Unicode.Scalar) {
        guard trailingMarks < Self.markLimit else {
            removedHiddenCharacters = true
            return
        }
        scalars.append(scalar)
        endsWithSpace = false
        trailingMarks += 1
    }
}
