extension JSON_Schema {

    public enum Kind: Sendable, Hashable, CaseIterable {
        case null
        case boolean
        case object
        case array
        case number
        case string
        case integer
    }
}

extension JSON_Schema.Kind {

    public init?(name: String) {
        guard let kind = Self.allCases.first(where: { $0.name == name }) else { return nil }
        self = kind
    }

    public var name: String {
        switch self {
        case .null: "null"
        case .boolean: "boolean"
        case .object: "object"
        case .array: "array"
        case .number: "number"
        case .string: "string"
        case .integer: "integer"
        }
    }
}
