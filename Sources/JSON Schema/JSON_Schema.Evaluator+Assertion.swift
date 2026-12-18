extension JSON_Schema.Evaluator {

    func assert(_ step: JSON_Schema.Step, _ outcome: inout JSON_Schema.Outcome) throws(JSON_Schema.Error) {
        guard try !holds(step.keyword, step.instance) else { return }
        outcome.failures.append(failure(step))
    }

    private func holds(_ keyword: JSON_Schema.Keyword, _ instance: IETF.RFC.`8259`.Value) throws(JSON_Schema.Error) -> Bool {
        switch (keyword, instance) {
        case (.type(.one(let kind)), _):
            return Self.kind(kind, instance)

        case (.type(.any(let kinds)), _):
            return kinds.contains { Self.kind($0, instance) }

        case (.enum(let values), _):
            return values.contains { JSON_Schema.equal($0, instance) }

        case (.const(let value), _):
            return JSON_Schema.equal(value, instance)

        case (.multipleOf(let divisor), .number(let number)):
            if let multiple = JSON_Schema.Decimal(number).isMultiple(of: JSON_Schema.Decimal(divisor)) {
                return multiple
            }
            let quotient = number.double / divisor.double
            return quotient.isFinite && quotient == quotient.rounded()

        case (.maximum(let limit), .number(let number)):
            return number.double <= limit.double

        case (.exclusiveMaximum(let limit), .number(let number)):
            return number.double < limit.double

        case (.minimum(let limit), .number(let number)):
            return number.double >= limit.double

        case (.exclusiveMinimum(let limit), .number(let number)):
            return number.double > limit.double

        case (.maxLength(let limit), .string(let text)):
            return Self.length(text) <= limit

        case (.minLength(let limit), .string(let text)):
            return limit <= Self.length(text)

        case (.pattern(let pattern), .string(let text)):
            return try Self.matches(pattern, text)

        case (.maxItems(let limit), .array(let array)):
            return Cardinal(UInt(array.count)) <= limit

        case (.minItems(let limit), .array(let array)):
            return limit <= Cardinal(UInt(array.count))

        case (.uniqueItems(true), .array(let array)):
            return array.indices.allSatisfy { first in
                array.indices.allSatisfy { second in first >= second || !JSON_Schema.equal(array[first], array[second]) }
            }

        case (.maxProperties(let limit), .object(let object)):
            return Cardinal(UInt(object.count)) <= limit

        case (.minProperties(let limit), .object(let object)):
            return limit <= Cardinal(UInt(object.count))

        case (.required(let names), .object(let object)):
            return names.allSatisfy { object[$0] != nil }

        case (.dependentRequired(let dependencies), .object(let object)):
            return dependencies.allSatisfy { dependency in
                object[dependency.name] == nil || dependency.required.allSatisfy { object[$0] != nil }
            }

        default:
            return true
        }
    }

    private static func length(_ text: String) -> Cardinal {
        Cardinal(UInt(text.utf8.count { $0 & 0b1100_0000 != 0b1000_0000 }))
    }

    private static func kind(_ kind: JSON_Schema.Kind, _ instance: IETF.RFC.`8259`.Value) -> Bool {
        switch (kind, instance) {
        case (.null, .null), (.boolean, .bool), (.object, .object), (.array, .array), (.number, .number),
            (.string, .string):
            true

        case (.integer, .number(let number)):
            number.isInteger

        default:
            false
        }
    }
}
