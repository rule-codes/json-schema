extension JSON_Schema {

    struct Decimal: Hashable {

        let negative: Bool

        let digits: [UInt8]

        let exponent: Int
    }
}

extension JSON_Schema.Decimal {

    init(_ number: IETF.RFC.`8259`.Number) {
        let text = Array(number.description.utf8)
        var index = 0
        let negative = text.first == UInt8(ascii: "-")
        if negative { index += 1 }
        var digits: [UInt8] = []
        var exponent = 0
        var fraction = false
        while index < text.count {
            let byte = text[index]
            if byte == UInt8(ascii: ".") {
                fraction = true
            } else if byte == UInt8(ascii: "e") || byte == UInt8(ascii: "E") {
                if let power = Int(String(decoding: text[(index + 1)...], as: UTF8.self).replacing("+", with: "")) {
                    exponent += power
                }
                break
            } else {
                digits.append(byte - UInt8(ascii: "0"))
                if fraction { exponent -= 1 }
            }
            index += 1
        }
        let leading = digits.firstIndex { $0 != 0 } ?? digits.endIndex
        digits.removeSubrange(..<leading)
        while digits.last == 0 {
            digits.removeLast()
            exponent += 1
        }
        if digits.isEmpty {
            self.init(negative: false, digits: [], exponent: 0)
        } else {
            self.init(negative: negative, digits: digits, exponent: exponent)
        }
    }
}

extension JSON_Schema.Decimal {

    func isMultiple(of divisor: Self) -> Bool? {
        guard !digits.isEmpty else { return true }
        let scale = Swift.min(exponent, divisor.exponent)
        guard let dividend = Self.integer(digits, shifted: exponent - scale),
            let base = Self.integer(divisor.digits, shifted: divisor.exponent - scale),
            base != 0
        else {
            return nil
        }
        return dividend % base == 0
    }

    private static func integer(_ digits: [UInt8], shifted: Int) -> UInt64? {
        guard shifted >= 0, digits.count + shifted <= 19 else { return nil }
        var value: UInt64 = 0
        for digit in digits + [UInt8](repeating: 0, count: shifted) {
            let (product, overflow) = value.multipliedReportingOverflow(by: 10)
            guard !overflow else { return nil }
            let (sum, carry) = product.addingReportingOverflow(UInt64(digit))
            guard !carry else { return nil }
            value = sum
        }
        return value
    }
}
