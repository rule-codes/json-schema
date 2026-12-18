extension JSON_Schema {

    public struct Dependency: Sendable, Hashable {

        public var name: String

        public var required: [String]

        public init(name: String, required: [String]) {
            self.name = name
            self.required = required
        }
    }
}
