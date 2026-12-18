extension JSON_Schema {

    public struct Object: Sendable, Hashable {

        public var keywords: [JSON_Schema.Keyword]

        public init(_ keywords: [JSON_Schema.Keyword] = []) {
            self.keywords = keywords
        }
    }
}
