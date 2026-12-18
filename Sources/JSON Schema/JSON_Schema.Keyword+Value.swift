extension JSON_Schema.Keyword {

    public init(name: String, value: IETF.RFC.`8259`.Value) throws(JSON_Schema.Error) {
        let read = JSON_Schema.Keyword.Reader(name: name, value: value)
        self =
            if let keyword = try read.core() {
                keyword
            } else if let keyword = try read.applicator() {
                keyword
            } else if let keyword = try read.assertion() {
                keyword
            } else if let keyword = try read.annotation() {
                keyword
            } else {
                .other(name: name, value: value)
            }
    }

    public var value: IETF.RFC.`8259`.Value {
        switch self {
        case .schema(let uri), .id(let uri), .ref(let uri), .dynamicRef(let uri):
            .string(uri.value)

        case .anchor(let text), .dynamicAnchor(let text), .comment(let text), .pattern(let text),
            .format(let text), .contentEncoding(let text), .contentMediaType(let text),
            .title(let text), .description(let text):
            .string(text)

        case .vocabulary(let vocabularies):
            .object(IETF.RFC.`8259`.Object(vocabularies.map { (key: $0.uri.value, value: .bool($0.required)) }))

        case .defs(let members), .dependentSchemas(let members), .properties(let members),
            .patternProperties(let members):
            .object(IETF.RFC.`8259`.Object(members.map { (key: $0.name, value: $0.schema.value) }))

        case .allOf(let schemas), .anyOf(let schemas), .oneOf(let schemas), .prefixItems(let schemas):
            .array(IETF.RFC.`8259`.Array(schemas.map(\.value)))

        case .not(let schema), .if(let schema), .then(let schema), .else(let schema), .items(let schema),
            .contains(let schema), .additionalProperties(let schema), .propertyNames(let schema),
            .unevaluatedItems(let schema), .unevaluatedProperties(let schema), .contentSchema(let schema):
            schema.value

        case .type(.one(let kind)):
            .string(kind.name)

        case .type(.any(let kinds)):
            .array(IETF.RFC.`8259`.Array(kinds.map { .string($0.name) }))

        case .enum(let values), .examples(let values):
            .array(IETF.RFC.`8259`.Array(values))

        case .const(let value), .default(let value), .other(_, let value):
            value

        case .multipleOf(let number), .maximum(let number), .exclusiveMaximum(let number),
            .minimum(let number), .exclusiveMinimum(let number):
            .number(number)

        case .maxLength(let count), .minLength(let count), .maxItems(let count), .minItems(let count),
            .maxContains(let count), .minContains(let count), .maxProperties(let count),
            .minProperties(let count):
            .number(Self.number(count))

        case .uniqueItems(let flag), .deprecated(let flag), .readOnly(let flag), .writeOnly(let flag):
            .bool(flag)

        case .required(let names):
            .array(IETF.RFC.`8259`.Array(names.map { .string($0) }))

        case .dependentRequired(let dependencies):
            .object(
                IETF.RFC.`8259`.Object(
                    dependencies.map { (key: $0.name, value: .array(IETF.RFC.`8259`.Array($0.required.map { .string($0) }))) }
                )
            )
        }
    }

    private static func number(_ count: Cardinal) -> IETF.RFC.`8259`.Number {
        if let integer = Int64(exactly: UInt(count)) {
            return IETF.RFC.`8259`.Number(integer)
        }
        let unsigned = UInt64(UInt(count))
        return IETF.RFC.`8259`.Number(unsigned, original: IETF.RFC.`8259`.Number.Original(utf8: String(unsigned)))
    }
}
