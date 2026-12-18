extension JSON_Schema {

    public enum Error: Swift.Error, Sendable, Hashable {

        case schema(IETF.RFC.`8259`.Value)

        case keyword(name: String, value: IETF.RFC.`8259`.Value)

        case reference(IETF.RFC.`3986`.URI)

        case vocabulary(IETF.RFC.`3986`.URI)

        case pattern(String)
    }
}
