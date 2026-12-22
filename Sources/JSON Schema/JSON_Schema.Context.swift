extension JSON_Schema {

    struct Context {

        var base: IETF.RFC.`3986`.URI

        var scope: [String]

        var vocabularies: Set<String>?

        var instance: JSON_Schema.Location

        var evaluation: JSON_Schema.Location
    }
}

extension JSON_Schema.Context {

    func entering(_ target: JSON_Schema.Target) -> Self {
        guard case .object(let object) = target.schema,
            object.keywords.contains(where: { if case .id = $0 { true } else { false } })
        else {
            return entering(target.base)
        }
        var context = self
        context.base = target.base
        return context
    }

    func entering(_ base: IETF.RFC.`3986`.URI) -> Self {
        var context = self
        context.base = base
        if (context.scope.last ?? JSON_Schema.Registry.root.value) != base.value {
            context.scope.append(base.value)
        }
        return context
    }

    func at(_ instance: JSON_Schema.Location, by evaluation: JSON_Schema.Location) -> Self {
        var context = self
        context.instance = instance
        context.evaluation = evaluation
        return context
    }

    func allows(_ vocabulary: String) -> Bool {
        vocabularies?.contains("https://json-schema.org/draft/2020-12/vocab/" + vocabulary) ?? true
    }
}
