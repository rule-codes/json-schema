extension JSON_Schema {

    public struct Location: Sendable, Hashable {

        public var tokens: [String]

        public init(_ tokens: [String] = []) {
            self.tokens = tokens
        }
    }
}

extension JSON_Schema.Location {

    public func appending(_ token: String) -> Self {
        Self(tokens + [token])
    }

    func appending(_ index: Int) -> Self {
        appending(String(index))
    }
}

extension JSON_Schema.Location: CustomStringConvertible {

    public var description: String {
        var text = ""
        for token in tokens {
            text.append("/")
            for character in token {
                switch character {
                case "~": text += "~0"
                case "/": text += "~1"
                default: text.append(character)
                }
            }
        }
        return text
    }
}
