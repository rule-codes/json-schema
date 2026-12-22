extension JSON_Schema {

    struct Registry {

        var resources: [String: JSON_Schema.Target] = [:]

        var anchors: [String: JSON_Schema.Target] = [:]

        var dynamic: Set<String> = []
    }
}

extension JSON_Schema.Registry {

    static let root = IETF.RFC.`3986`.URI(unchecked: "https://json-schema.invalid/schema")

    static func absolute(_ uri: IETF.RFC.`3986`.URI) -> String {
        String(uri.value.prefix { $0 != "#" })
    }

    static func fragment(_ uri: IETF.RFC.`3986`.URI) -> String? {
        guard let index = uri.value.firstIndex(of: "#") else { return nil }
        let text = uri.value[uri.value.index(after: index)...]
        return String(decoding: IETF.RFC.`3986`.percentDecode(text.utf8), as: UTF8.self)
    }

    static func resolve(
        _ reference: IETF.RFC.`3986`.URI,
        against base: IETF.RFC.`3986`.URI
    ) throws(JSON_Schema.Error) -> IETF.RFC.`3986`.URI {
        do {
            return try base.resolve(reference)
        } catch {
            throw .reference(reference)
        }
    }

    static func resolve(
        _ reference: String,
        against base: IETF.RFC.`3986`.URI
    ) throws(JSON_Schema.Error) -> IETF.RFC.`3986`.URI {
        do {
            return try base.resolve(reference)
        } catch {
            throw .reference(base)
        }
    }

    mutating func register(_ schema: JSON_Schema, at uri: IETF.RFC.`3986`.URI) throws(JSON_Schema.Error) {
        let base = uri.value.contains("#") ? IETF.RFC.`3986`.URI(unchecked: Self.absolute(uri)) : uri
        resources[base.value] = JSON_Schema.Target(schema: schema, base: base)
        try walk(schema, base: base)
    }

    private mutating func walk(_ schema: JSON_Schema, base: IETF.RFC.`3986`.URI) throws(JSON_Schema.Error) {
        guard case .object(let object) = schema else { return }
        let parent = base
        var base = base
        for case .id(let id) in object.keywords {
            base = IETF.RFC.`3986`.URI(unchecked: Self.absolute(try Self.resolve(id, against: base)))
            resources[base.value] = JSON_Schema.Target(schema: schema, base: parent)
        }
        for keyword in object.keywords {
            switch keyword {
            case .anchor(let name):
                anchors[base.value + "#" + name] = JSON_Schema.Target(schema: schema, base: parent)

            case .dynamicAnchor(let name):
                anchors[base.value + "#" + name] = JSON_Schema.Target(schema: schema, base: parent)
                dynamic.insert(base.value + "#" + name)

            default:
                break
            }
            for subschema in keyword.subschemas {
                try walk(subschema, base: base)
            }
        }
    }
}

extension JSON_Schema.Registry {

    func target(
        _ reference: IETF.RFC.`3986`.URI,
        base: IETF.RFC.`3986`.URI
    ) throws(JSON_Schema.Error) -> JSON_Schema.Target {
        let uri = try Self.resolve(reference, against: base)
        let document = Self.absolute(uri)
        let fragment = Self.fragment(uri) ?? ""
        if fragment.isEmpty {
            guard let target = resources[document] else { throw .reference(reference) }
            return target
        }
        guard fragment.hasPrefix("/") else {
            guard let target = anchors[document + "#" + fragment] else { throw .reference(reference) }
            return target
        }
        guard let resource = resources[document] else { throw .reference(reference) }
        var value = resource.schema.value
        var base = resource.base
        for token in fragment.dropFirst().split(separator: "/", omittingEmptySubsequences: false) {
            let name = String(token).replacing("~1", with: "/").replacing("~0", with: "~")
            if case .object(let object) = value, let id = object["$id"]?.string {
                base = IETF.RFC.`3986`.URI(unchecked: Self.absolute(try Self.resolve(id, against: base)))
            }
            switch value {
            case .object(let object):
                guard let next = object[name] else { throw .reference(reference) }
                value = next

            case .array(let array):
                guard let index = Int(name), array.indices.contains(index) else { throw .reference(reference) }
                value = array[index]

            default:
                throw .reference(reference)
            }
        }
        return JSON_Schema.Target(schema: try JSON_Schema(value), base: base)
    }
}
