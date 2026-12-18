extension JSON_Schema.Evaluator {

    func apply(_ step: JSON_Schema.Step, _ outcome: inout JSON_Schema.Outcome) throws(JSON_Schema.Error) {
        let context = step.context
        switch step.keyword {
        case .allOf(let schemas):
            for (index, schema) in schemas.enumerated() {
                outcome.absorb(try evaluate(schema, step.instance, at: context.instance, by: context.evaluation.appending(index), context))
            }

        case .anyOf(let schemas):
            var valid = false
            for (index, schema) in schemas.enumerated() {
                let result = try evaluate(schema, step.instance, at: context.instance, by: context.evaluation.appending(index), context)
                outcome.annotate(result)
                valid = valid || result.valid
            }
            if !valid { outcome.failures.append(failure(step)) }

        case .oneOf(let schemas):
            var valid: [JSON_Schema.Outcome] = []
            for (index, schema) in schemas.enumerated() {
                let result = try evaluate(schema, step.instance, at: context.instance, by: context.evaluation.appending(index), context)
                if result.valid { valid.append(result) }
            }
            if valid.count == 1, let result = valid.first {
                outcome.annotate(result)
            } else {
                outcome.failures.append(failure(step))
            }

        case .not(let schema):
            if try evaluate(schema, step.instance, context).valid {
                outcome.failures.append(failure(step))
            }

        case .if(let schema):
            try condition(schema, step, &outcome)

        case .dependentSchemas(let members):
            guard case .object(let object) = step.instance else { return }
            for member in members where object[member.name] != nil {
                outcome.absorb(try evaluate(member.schema, step.instance, at: context.instance, by: context.evaluation.appending(member.name), context))
            }

        case .prefixItems(let schemas):
            guard case .array(let array) = step.instance else { return }
            for (index, element) in zip(schemas.indices, array) {
                let result = try evaluate(schemas[index], element, at: context.instance.appending(index), by: context.evaluation.appending(index), context)
                outcome.failures += result.failures
                outcome.items.insert(index)
            }

        case .items(let schema):
            guard case .array(let array) = step.instance else { return }
            let start =
                step.object.keywords.lazy.compactMap { keyword -> Int? in
                    guard case .prefixItems(let schemas) = keyword else { return nil }
                    return schemas.count
                }.first ?? 0
            for index in array.indices where index >= start {
                let result = try evaluate(schema, array[index], at: context.instance.appending(index), by: context.evaluation, context)
                outcome.failures += result.failures
                outcome.items.insert(index)
            }

        case .contains(let schema):
            try contains(schema, step, &outcome)

        case .properties(let members):
            guard case .object(let object) = step.instance else { return }
            for member in members {
                guard let value = object[member.name] else { continue }
                let result = try evaluate(member.schema, value, at: context.instance.appending(member.name), by: context.evaluation.appending(member.name), context)
                outcome.failures += result.failures
                outcome.properties.insert(member.name)
            }

        case .patternProperties(let members):
            guard case .object(let object) = step.instance else { return }
            for member in members {
                for property in object where try Self.matches(member.name, property.key) {
                    let result = try evaluate(member.schema, property.value, at: context.instance.appending(property.key), by: context.evaluation.appending(member.name), context)
                    outcome.failures += result.failures
                    outcome.properties.insert(property.key)
                }
            }

        case .additionalProperties(let schema):
            guard case .object(let object) = step.instance else { return }
            for property in object where try !Self.declared(property.key, in: step.object) {
                let result = try evaluate(schema, property.value, at: context.instance.appending(property.key), by: context.evaluation, context)
                outcome.failures += result.failures
                outcome.properties.insert(property.key)
            }

        case .propertyNames(let schema):
            guard case .object(let object) = step.instance else { return }
            for property in object {
                let result = try evaluate(schema, .string(property.key), at: context.instance.appending(property.key), by: context.evaluation, context)
                outcome.failures += result.failures
            }

        default:
            break
        }
    }

    private func condition(_ schema: JSON_Schema, _ step: JSON_Schema.Step, _ outcome: inout JSON_Schema.Outcome) throws(JSON_Schema.Error) {
        let context = step.context
        let test = try evaluate(schema, step.instance, context)
        outcome.annotate(test)
        let parent = JSON_Schema.Location(context.evaluation.tokens.dropLast())
        for keyword in step.object.keywords {
            switch keyword {
            case .then(let branch) where test.valid, .else(let branch) where !test.valid:
                outcome.absorb(try evaluate(branch, step.instance, at: context.instance, by: parent.appending(keyword.name), context))

            default:
                break
            }
        }
    }

    private func contains(_ schema: JSON_Schema, _ step: JSON_Schema.Step, _ outcome: inout JSON_Schema.Outcome) throws(JSON_Schema.Error) {
        guard case .array(let array) = step.instance else { return }
        let context = step.context
        var matched: Set<Int> = []
        for index in array.indices {
            let result = try evaluate(schema, array[index], at: context.instance.appending(index), by: context.evaluation, context)
            if result.valid { matched.insert(index) }
        }
        outcome.items.formUnion(matched)
        let count = Cardinal(UInt(matched.count))
        var minimum: JSON_Schema.Keyword?
        var maximum: JSON_Schema.Keyword?
        for keyword in step.object.keywords {
            switch keyword {
            case .minContains: minimum = keyword
            case .maxContains: maximum = keyword
            default: break
            }
        }
        let parent = JSON_Schema.Location(context.evaluation.tokens.dropLast())
        if case .minContains(let limit) = minimum, step.context.allows("validation") {
            if count < limit {
                outcome.failures.append(JSON_Schema.Failure(keyword: minimum, instance: context.instance, evaluation: parent.appending("minContains")))
            }
        } else if matched.isEmpty {
            outcome.failures.append(failure(step))
        }
        if case .maxContains(let limit) = maximum, step.context.allows("validation"), limit < count {
            outcome.failures.append(JSON_Schema.Failure(keyword: maximum, instance: context.instance, evaluation: parent.appending("maxContains")))
        }
    }

    func unevaluated(_ step: JSON_Schema.Step, _ outcome: inout JSON_Schema.Outcome) throws(JSON_Schema.Error) {
        let context = step.context
        switch (step.keyword, step.instance) {
        case (.unevaluatedItems(let schema), .array(let array)):
            for index in array.indices where !outcome.items.contains(index) {
                let result = try evaluate(schema, array[index], at: context.instance.appending(index), by: context.evaluation, context)
                outcome.failures += result.failures
                outcome.items.insert(index)
            }

        case (.unevaluatedProperties(let schema), .object(let object)):
            for property in object where !outcome.properties.contains(property.key) {
                let result = try evaluate(schema, property.value, at: context.instance.appending(property.key), by: context.evaluation, context)
                outcome.failures += result.failures
                outcome.properties.insert(property.key)
            }

        default:
            break
        }
    }

    private static func declared(_ name: String, in object: JSON_Schema.Object) throws(JSON_Schema.Error) -> Bool {
        for keyword in object.keywords {
            switch keyword {
            case .properties(let members):
                if members.contains(where: { $0.name == name }) { return true }

            case .patternProperties(let members):
                for member in members where try matches(member.name, name) {
                    return true
                }

            default:
                break
            }
        }
        return false
    }

    static func matches(_ pattern: String, _ text: String) throws(JSON_Schema.Error) -> Bool {
        let regex: Regex<AnyRegexOutput>
        do {
            regex = try Regex(pattern).matchingSemantics(.unicodeScalar)
        } catch {
            throw .pattern(pattern)
        }
        return text.contains(regex)
    }
}
