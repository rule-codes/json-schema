extension JSON_Schema {

    public init(_ value: IETF.RFC.`8259`.Value) throws(JSON_Schema.Error) {
        switch value {
        case .bool(let boolean):
            self = .boolean(boolean)

        case .object(let object):
            var keywords: [JSON_Schema.Keyword] = []
            keywords.reserveCapacity(object.count)
            for member in object {
                keywords.append(try JSON_Schema.Keyword(name: member.key, value: member.value))
            }
            self = .object(JSON_Schema.Object(keywords))

        default:
            throw .schema(value)
        }
    }

    public var value: IETF.RFC.`8259`.Value {
        switch self {
        case .boolean(let boolean):
            return .bool(boolean)

        case .object(let object):
            return .object(IETF.RFC.`8259`.Object(object.keywords.map { (key: $0.name, value: $0.value) }))
        }
    }
}
