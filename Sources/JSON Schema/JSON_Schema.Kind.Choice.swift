extension JSON_Schema.Kind {

    public enum Choice: Sendable, Hashable {
        case one(JSON_Schema.Kind)
        case any([JSON_Schema.Kind])
    }
}
