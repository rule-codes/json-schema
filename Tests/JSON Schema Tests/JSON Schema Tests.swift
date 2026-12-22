import JSON_Schema
import Testing

enum `JSON Schema Tests` {}

extension `JSON Schema Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }
}

extension `JSON Schema Tests`.Test.Integration {

    @Test(arguments: Fixture.specification)
    func `each schema of the specification is read and written back unchanged`(_ fixture: Fixture) throws {
        let value = try fixture.value()
        let schema = try JSON_Schema(value)
        #expect(schema.value == value)
        #expect(Fixture.text(schema.value) == Fixture.text(value))
    }

    @Test
    func `no schema of the specification falls back to an unknown keyword it should know`() throws {
        var unknown: [String] = []
        for fixture in Fixture.specification {
            unknown += Self.others(try JSON_Schema(fixture.value()))
        }
        #expect(unknown.isEmpty)
    }

    private static func others(_ schema: JSON_Schema) -> [String] {
        guard case .object(let object) = schema else { return [] }
        return object.keywords.flatMap { keyword -> [String] in
            switch keyword {
            case .other(let name, _):
                return [name]

            case .defs(let members), .properties(let members), .patternProperties(let members),
                .dependentSchemas(let members):
                return members.flatMap { others($0.schema) }

            case .allOf(let schemas), .anyOf(let schemas), .oneOf(let schemas), .prefixItems(let schemas):
                return schemas.flatMap(others)

            case .not(let schema), .if(let schema), .then(let schema), .else(let schema), .items(let schema),
                .contains(let schema), .additionalProperties(let schema), .propertyNames(let schema),
                .unevaluatedItems(let schema), .unevaluatedProperties(let schema), .contentSchema(let schema):
                return others(schema)

            default:
                return []
            }
        }
    }
}

extension `JSON Schema Tests`.Test.Unit {

    @Test
    func `an anchor may continue with digits, hyphens and full stops`() throws {
        let schema = try JSON_Schema(Fixture.parse(##"{"$anchor": "a1-b.c"}"##))
        guard case .object(let object) = schema else {
            Issue.record("Expected a schema object")
            return
        }
        #expect(object.keywords == [.anchor("a1-b.c")])
    }

    @Test
    func `dependent required names are written as they were read`() throws {
        let text = ##"{"dependentRequired":{"card":["address","name"]}}"##
        #expect(Fixture.text(try JSON_Schema(Fixture.parse(text)).value) == text)
    }

    @Test
    func `a boolean is a schema`() throws {
        #expect(try JSON_Schema(Fixture.parse("true")) == .boolean(true))
        #expect(try JSON_Schema(Fixture.parse("false")) == .boolean(false))
    }

    @Test
    func `keywords are read as their types, in order`() throws {
        let schema = try JSON_Schema(
            Fixture.parse(
                ##"{"$ref": "#/$defs/positiveInteger", "type": ["string", "null"], "maxLength": 255, "x-note": 1}"##
            )
        )
        guard case .object(let object) = schema else {
            Issue.record("Expected a schema object")
            return
        }
        #expect(object.keywords.map(\.name) == ["$ref", "type", "maxLength", "x-note"])
        #expect(object.keywords[0] == .ref(try IETF.RFC.`3986`.URI("#/$defs/positiveInteger")))
        #expect(object.keywords[1] == .type(.any([.string, .null])))
        #expect(object.keywords[2] == .maxLength(255))
        #expect(object.keywords[3] == .other(name: "x-note", value: 1))
    }

    @Test
    func `a schema built in Swift is written as JSON`() {
        let schema = JSON_Schema.object(
            JSON_Schema.Object([
                .schema(JSON_Schema.dialect),
                .type(.one(.object)),
                .properties([JSON_Schema.Member(name: "name", schema: .object(JSON_Schema.Object([.type(.one(.string))])))]),
                .required(["name"]),
                .additionalProperties(.boolean(false)),
            ])
        )
        #expect(
            Fixture.text(schema.value)
                == #"{"$schema":"https://json-schema.org/draft/2020-12/schema","type":"object","#
                + #""properties":{"name":{"type":"string"}},"required":["name"],"additionalProperties":false}"#
        )
    }
}

extension `JSON Schema Tests`.Test.`Edge Case` {

    @Test
    func `a value that is neither a boolean nor an object is no schema`() throws {
        #expect(try Fixture.failure(Fixture.parse("1")) == .schema(1))
        #expect(try Fixture.failure(Fixture.parse(#"{"items": "string"}"#)) == .schema("string"))
    }

    @Test
    func `a keyword's value must have the form its document gives it`() throws {
        #expect(try Fixture.failure(Fixture.parse(#"{"type": "text"}"#)) == .keyword(name: "type", value: "text"))
        #expect(try Fixture.failure(Fixture.parse(#"{"type": ["string", "string"]}"#)) == .keyword(name: "type", value: ["string", "string"]))
        #expect(try Fixture.failure(Fixture.parse(#"{"minLength": -1}"#)) == .keyword(name: "minLength", value: -1))
        #expect(try Fixture.failure(Fixture.parse(#"{"multipleOf": 0}"#)) == .keyword(name: "multipleOf", value: 0))
        #expect(try Fixture.failure(Fixture.parse(#"{"allOf": []}"#)) == .keyword(name: "allOf", value: []))
        #expect(try Fixture.failure(Fixture.parse(#"{"required": ["a", "a"]}"#)) == .keyword(name: "required", value: ["a", "a"]))
        #expect(try Fixture.failure(Fixture.parse(#"{"$anchor": "1st"}"#)) == .keyword(name: "$anchor", value: "1st"))
    }

    @Test
    func `a non-negative integer may be written with a zero fraction`() throws {
        #expect(try JSON_Schema(Fixture.parse(#"{"minItems": 2.0}"#)) == .object(JSON_Schema.Object([.minItems(2)])))
    }
}
