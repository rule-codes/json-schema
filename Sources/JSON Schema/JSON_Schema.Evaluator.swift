extension JSON_Schema {

    struct Evaluator {

        let registry: JSON_Schema.Registry
    }
}

extension JSON_Schema.Evaluator {

    func evaluate(
        _ schema: JSON_Schema,
        _ instance: IETF.RFC.`8259`.Value,
        _ context: JSON_Schema.Context
    ) throws(JSON_Schema.Error) -> JSON_Schema.Outcome {
        switch schema {
        case .boolean(true):
            return JSON_Schema.Outcome()

        case .boolean(false):
            let failure = JSON_Schema.Failure(keyword: nil, instance: context.instance, evaluation: context.evaluation)
            return JSON_Schema.Outcome(failures: [failure])

        case .object(let object):
            return try evaluate(object, instance, try enter(object, context))
        }
    }

    private func enter(
        _ object: JSON_Schema.Object,
        _ context: JSON_Schema.Context
    ) throws(JSON_Schema.Error) -> JSON_Schema.Context {
        var context = context
        for keyword in object.keywords {
            switch keyword {
            case .schema(let uri):
                context.vocabularies = try vocabularies(uri)

            case .id(let id):
                let uri = try JSON_Schema.Registry.resolve(id, against: context.base)
                context = context.entering(IETF.RFC.`3986`.URI(unchecked: JSON_Schema.Registry.absolute(uri)))

            default:
                break
            }
        }
        return context
    }

    private func vocabularies(_ uri: IETF.RFC.`3986`.URI) throws(JSON_Schema.Error) -> Set<String>? {
        let document = JSON_Schema.Registry.absolute(uri)
        guard document != JSON_Schema.dialect.value else { return nil }
        guard let meta = registry.resources[document] else { throw .reference(uri) }
        guard case .object(let object) = meta.schema else { return nil }
        for case .vocabulary(let vocabularies) in object.keywords {
            for vocabulary in vocabularies where vocabulary.required && !Self.known.contains(vocabulary.uri.value) {
                throw .vocabulary(vocabulary.uri)
            }
            return Set(vocabularies.map(\.uri.value))
        }
        return nil
    }

    private static let known: Set<String> = Set(
        ["core", "applicator", "unevaluated", "validation", "meta-data", "format-annotation", "content"].map {
            "https://json-schema.org/draft/2020-12/vocab/" + $0
        }
    )

    private func evaluate(
        _ object: JSON_Schema.Object,
        _ instance: IETF.RFC.`8259`.Value,
        _ context: JSON_Schema.Context
    ) throws(JSON_Schema.Error) -> JSON_Schema.Outcome {
        var outcome = JSON_Schema.Outcome()
        for keyword in object.keywords {
            let step = JSON_Schema.Step(
                keyword: keyword,
                object: object,
                instance: instance,
                context: context.at(context.instance, by: context.evaluation.appending(keyword.name))
            )
            switch keyword {
            case .ref, .dynamicRef:
                try reference(step, &outcome)

            case .unevaluatedItems, .unevaluatedProperties:
                break

            default:
                if context.allows("applicator") {
                    try apply(step, &outcome)
                }
                if context.allows("validation") {
                    try assert(step, &outcome)
                }
            }
        }
        if context.allows("unevaluated") {
            for keyword in object.keywords {
                let step = JSON_Schema.Step(
                    keyword: keyword,
                    object: object,
                    instance: instance,
                    context: context.at(context.instance, by: context.evaluation.appending(keyword.name))
                )
                try unevaluated(step, &outcome)
            }
        }
        return outcome
    }

    private func reference(_ step: JSON_Schema.Step, _ outcome: inout JSON_Schema.Outcome) throws(JSON_Schema.Error) {
        switch step.keyword {
        case .ref(let uri):
            let target = try registry.target(uri, base: step.context.base)
            outcome.absorb(try evaluate(target.schema, step.instance, step.context.entering(target)))

        case .dynamicRef(let uri):
            let target = try dynamic(uri, step.context)
            outcome.absorb(try evaluate(target.schema, step.instance, step.context.entering(target)))

        default:
            break
        }
    }

    private func dynamic(
        _ reference: IETF.RFC.`3986`.URI,
        _ context: JSON_Schema.Context
    ) throws(JSON_Schema.Error) -> JSON_Schema.Target {
        let target = try registry.target(reference, base: context.base)
        let uri = try JSON_Schema.Registry.resolve(reference, against: context.base)
        guard let fragment = JSON_Schema.Registry.fragment(uri), !fragment.isEmpty, !fragment.hasPrefix("/"),
            registry.dynamic.contains(JSON_Schema.Registry.absolute(uri) + "#" + fragment)
        else {
            return target
        }
        for resource in [JSON_Schema.Registry.root.value] + context.scope
        where registry.dynamic.contains(resource + "#" + fragment) {
            if let outer = registry.anchors[resource + "#" + fragment] {
                return outer
            }
        }
        return target
    }

    func failure(_ step: JSON_Schema.Step) -> JSON_Schema.Failure {
        JSON_Schema.Failure(keyword: step.keyword, instance: step.context.instance, evaluation: step.context.evaluation)
    }

    func evaluate(
        _ schema: JSON_Schema,
        _ instance: IETF.RFC.`8259`.Value,
        at location: JSON_Schema.Location,
        by evaluation: JSON_Schema.Location,
        _ context: JSON_Schema.Context
    ) throws(JSON_Schema.Error) -> JSON_Schema.Outcome {
        try evaluate(schema, instance, context.at(location, by: evaluation))
    }
}
