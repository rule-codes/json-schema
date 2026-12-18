extension JSON_Schema {

    public struct Failure: Sendable, Hashable {

        public var keyword: JSON_Schema.Keyword?

        public var instance: JSON_Schema.Location

        public var evaluation: JSON_Schema.Location

        public init(keyword: JSON_Schema.Keyword?, instance: JSON_Schema.Location, evaluation: JSON_Schema.Location) {
            self.keyword = keyword
            self.instance = instance
            self.evaluation = evaluation
        }
    }
}
