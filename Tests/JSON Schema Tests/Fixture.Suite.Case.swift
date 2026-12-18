import JSON_Schema

extension Fixture.Suite {

    struct Case {
        let description: String
        let schema: JSON_Schema
        let resources: [IETF.RFC.`3986`.URI: JSON_Schema]
        let tests: [(description: String, data: IETF.RFC.`8259`.Value, valid: Bool)]
    }
}

extension Fixture.Suite.Case {

    static let release = 2020

    static func cases(_ fixture: Fixture) throws(Fixture.Suite.Error) -> [Self] {
        let value: IETF.RFC.`8259`.Value
        do {
            value = try fixture.value()
        } catch {
            throw .json(error)
        }
        guard let tests = value["tests"]?.array else { return [] }
        var cases: [Self] = []
        for test in tests where applies(test) {
            var resources: [IETF.RFC.`3986`.URI: JSON_Schema] = [:]
            for member in test["externalSchemas"]?.object ?? [:] {
                let uri: IETF.RFC.`3986`.URI
                do {
                    uri = try IETF.RFC.`3986`.URI(member.key)
                } catch {
                    throw .uri(error)
                }
                do {
                    resources[uri] = try JSON_Schema(member.value)
                } catch {
                    throw .schema(error)
                }
            }
            let schema: JSON_Schema
            do {
                schema = try JSON_Schema(test["schema"] ?? true)
            } catch {
                throw .schema(error)
            }
            cases.append(
                Self(
                    description: test["description"]?.string ?? "",
                    schema: schema,
                    resources: resources,
                    tests: (test["tests"]?.array ?? []).map {
                        (description: $0["description"]?.string ?? "", data: $0["data"] ?? .null, valid: $0["valid"]?.bool ?? false)
                    }
                )
            )
        }
        return cases
    }

    private static func applies(_ test: IETF.RFC.`8259`.Value) -> Bool {
        let tags = test["tags"]?.array.map { Array($0) } ?? []
        guard !tags.contains("format-assertion") else { return false }
        guard let compatibility = test["compatibility"]?.string else { return true }
        var valid = true
        for constraint in compatibility.split(separator: ",") {
            let version: Int
            if constraint.hasPrefix("<=") {
                version = Int(constraint.dropFirst(2)) ?? 0
                valid = release <= version
            } else if constraint.hasPrefix("=") {
                version = Int(constraint.dropFirst()) ?? 0
                valid = release == version
            } else {
                version = Int(constraint) ?? 0
                valid = release >= version
            }
            if release <= version { break }
        }
        return valid
    }
}
