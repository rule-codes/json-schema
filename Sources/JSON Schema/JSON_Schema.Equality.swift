extension JSON_Schema {

    static func equal(_ lhs: IETF.RFC.`8259`.Value, _ rhs: IETF.RFC.`8259`.Value) -> Bool {
        switch (lhs, rhs) {
        case (.null, .null):
            return true

        case (.bool(let left), .bool(let right)):
            return left == right

        case (.string(let left), .string(let right)):
            return left.utf8.elementsEqual(right.utf8)

        case (.number(let left), .number(let right)):
            return Decimal(left) == Decimal(right)

        case (.array(let left), .array(let right)):
            return left.count == right.count && zip(left, right).allSatisfy { equal($0, $1) }

        case (.object(let left), .object(let right)):
            return left.count == right.count
                && left.allSatisfy { member in right[member.key].map { equal(member.value, $0) } ?? false }

        default:
            return false
        }
    }
}
