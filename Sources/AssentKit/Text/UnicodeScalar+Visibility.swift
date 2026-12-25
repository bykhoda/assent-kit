extension Unicode.Scalar {
    var breaksLine: Bool {
        properties.generalCategory == .control
            || properties.generalCategory == .lineSeparator
            || properties.generalCategory == .paragraphSeparator
    }

    var isCombiningMark: Bool {
        properties.generalCategory == .nonspacingMark || properties.generalCategory == .enclosingMark
    }

    /// Joiners and variation selectors stay: Persian, Indic scripts and emoji are unreadable without them.
    var isHidden: Bool {
        switch value {
        case 0x200C, 0x200D, 0xFE00...0xFE0F:
            false
        default:
            properties.generalCategory == .control || properties.isDefaultIgnorableCodePoint
        }
    }
}
