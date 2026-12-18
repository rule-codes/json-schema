extension JSON_Schema.Keyword {

    var subschemas: [JSON_Schema] {
        switch self {
        case .defs(let members), .properties(let members), .patternProperties(let members),
            .dependentSchemas(let members):
            members.map(\.schema)

        case .allOf(let schemas), .anyOf(let schemas), .oneOf(let schemas), .prefixItems(let schemas):
            schemas

        case .not(let schema), .if(let schema), .then(let schema), .else(let schema), .items(let schema),
            .contains(let schema), .additionalProperties(let schema), .propertyNames(let schema),
            .unevaluatedItems(let schema), .unevaluatedProperties(let schema), .contentSchema(let schema):
            [schema]

        default:
            []
        }
    }
}
