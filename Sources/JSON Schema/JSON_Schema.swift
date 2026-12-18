public enum JSON_Schema: Sendable, Hashable {

    case boolean(Bool)

    case object(Object)
}

extension JSON_Schema {

    public static let dialect = IETF.RFC.`3986`.URI(unchecked: "https://json-schema.org/draft/2020-12/schema")
}
