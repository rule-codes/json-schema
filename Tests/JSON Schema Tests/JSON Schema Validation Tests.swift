import JSON_Schema
import Testing

extension `JSON Schema Tests`.Test.Unit {

    @Test
    func `a valid instance has no failures`() throws {
        let schema = try JSON_Schema(Fixture.parse(#"{"type": "object", "required": ["name"]}"#))
        #expect(try schema.validate(Fixture.parse(#"{"name": "Ada"}"#)) == [])
    }

    @Test
    func `a failure names its keyword and where in the instance it failed`() throws {
        let schema = try JSON_Schema(
            Fixture.parse(#"{"properties": {"tags": {"items": {"type": "string"}}}, "required": ["name"]}"#)
        )
        let failures = try schema.validate(Fixture.parse(#"{"tags": ["a", 1]}"#))
        #expect(
            failures == [
                JSON_Schema.Failure(
                    keyword: .type(.one(.string)),
                    instance: JSON_Schema.Location(["tags", "1"]),
                    evaluation: JSON_Schema.Location(["properties", "tags", "items", "type"])
                ),
                JSON_Schema.Failure(
                    keyword: .required(["name"]),
                    instance: JSON_Schema.Location(),
                    evaluation: JSON_Schema.Location(["required"])
                ),
            ]
        )
        #expect(failures.map(\.instance.description) == ["/tags/1", ""])
    }

    @Test
    func `the schema false fails without a keyword`() throws {
        let failures = try JSON_Schema.boolean(false).validate(Fixture.parse("1"))
        #expect(failures == [JSON_Schema.Failure(keyword: nil, instance: JSON_Schema.Location(), evaluation: JSON_Schema.Location())])
    }

    @Test
    func `a location escapes its tokens as a JSON pointer`() {
        #expect(JSON_Schema.Location(["a/b", "c~d"]).description == "/a~1b/c~0d")
    }
}

extension `JSON Schema Tests`.Test.`Edge Case` {

    @Test
    func `a reference that resolves to no schema throws`() throws {
        let schema = try JSON_Schema(Fixture.parse(##"{"$ref": "#/$defs/missing"}"##))
        #expect(throws: JSON_Schema.Error.reference(try IETF.RFC.`3986`.URI("#/$defs/missing"))) {
            try schema.validate(Fixture.parse("1"))
        }
    }

    @Test
    func `a resource given by its URI is found by reference`() throws {
        let schema = try JSON_Schema(Fixture.parse(#"{"$ref": "https://example.com/name.json"}"#))
        let name = try JSON_Schema(Fixture.parse(#"{"type": "string"}"#))
        let resources = [try IETF.RFC.`3986`.URI("https://example.com/name.json"): name]
        #expect(try schema.validate(Fixture.parse(#""Ada""#), resources: resources) == [])
        #expect(try schema.validate(Fixture.parse("1"), resources: resources).map(\.keyword) == [.type(.one(.string))])
    }
}
