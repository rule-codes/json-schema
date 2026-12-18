import JSON_Schema

extension Fixture.Suite {

    enum Error: Swift.Error {
        case json(IETF.RFC.`8259`.Error)
        case uri(IETF.RFC.`3986`.Error)
        case schema(JSON_Schema.Error)
    }
}
