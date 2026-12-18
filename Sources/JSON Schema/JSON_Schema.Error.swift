extension JSON_Schema {

    public enum Error: Swift.Error, Sendable, Hashable {

        case schema(IETF.RFC.`8259`.Value)

        case keyword(name: String, value: IETF.RFC.`8259`.Value)
    }
}
