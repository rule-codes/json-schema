extension JSON_Schema {

    public struct Vocabulary: Sendable, Hashable {

        public var uri: IETF.RFC.`3986`.URI

        public var required: Bool

        public init(uri: IETF.RFC.`3986`.URI, required: Bool) {
            self.uri = uri
            self.required = required
        }
    }
}
