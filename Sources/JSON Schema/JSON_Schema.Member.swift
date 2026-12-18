extension JSON_Schema {

    public struct Member: Sendable, Hashable {

        public var name: String

        public var schema: JSON_Schema

        public init(name: String, schema: JSON_Schema) {
            self.name = name
            self.schema = schema
        }
    }
}
