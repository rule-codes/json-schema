extension JSON_Schema {

    public func validate(
        _ instance: IETF.RFC.`8259`.Value,
        resources: [IETF.RFC.`3986`.URI: JSON_Schema] = [:]
    ) throws(JSON_Schema.Error) -> [JSON_Schema.Failure] {
        var registry = JSON_Schema.Registry()
        for (uri, schema) in resources {
            try registry.register(schema, at: uri)
        }
        try registry.register(self, at: JSON_Schema.Registry.root)
        let context = JSON_Schema.Context(
            base: JSON_Schema.Registry.root,
            scope: [JSON_Schema.Registry.root.value],
            vocabularies: nil,
            instance: JSON_Schema.Location(),
            evaluation: JSON_Schema.Location()
        )
        return try JSON_Schema.Evaluator(registry: registry).evaluate(self, instance, context).failures
    }
}
