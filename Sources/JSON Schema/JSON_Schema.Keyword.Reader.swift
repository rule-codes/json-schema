extension JSON_Schema.Keyword {

    struct Reader {
        let name: String
        let value: IETF.RFC.`8259`.Value
    }
}

extension JSON_Schema.Keyword.Reader {

    func core() throws(JSON_Schema.Error) -> JSON_Schema.Keyword? {
        switch name {
        case "$schema": .schema(try uri())
        case "$vocabulary": .vocabulary(try vocabularies())
        case "$id": .id(try uri())
        case "$anchor": .anchor(try anchor())
        case "$dynamicAnchor": .dynamicAnchor(try anchor())
        case "$ref": .ref(try uri())
        case "$dynamicRef": .dynamicRef(try uri())
        case "$defs": .defs(try members())
        case "$comment": .comment(try string())
        default: nil
        }
    }

    func applicator() throws(JSON_Schema.Error) -> JSON_Schema.Keyword? {
        switch name {
        case "allOf": .allOf(try schemas())
        case "anyOf": .anyOf(try schemas())
        case "oneOf": .oneOf(try schemas())
        case "not": .not(try schema())
        case "if": .if(try schema())
        case "then": .then(try schema())
        case "else": .else(try schema())
        case "dependentSchemas": .dependentSchemas(try members())
        case "prefixItems": .prefixItems(try schemas())
        case "items": .items(try schema())
        case "contains": .contains(try schema())
        case "properties": .properties(try members())
        case "patternProperties": .patternProperties(try members())
        case "additionalProperties": .additionalProperties(try schema())
        case "propertyNames": .propertyNames(try schema())
        case "unevaluatedItems": .unevaluatedItems(try schema())
        case "unevaluatedProperties": .unevaluatedProperties(try schema())
        default: nil
        }
    }

    func assertion() throws(JSON_Schema.Error) -> JSON_Schema.Keyword? {
        switch name {
        case "type": .type(try kinds())
        case "enum": .enum(try array())
        case "const": .const(value)
        case "multipleOf": .multipleOf(try positive())
        case "maximum": .maximum(try number())
        case "exclusiveMaximum": .exclusiveMaximum(try number())
        case "minimum": .minimum(try number())
        case "exclusiveMinimum": .exclusiveMinimum(try number())
        case "maxLength": .maxLength(try count())
        case "minLength": .minLength(try count())
        case "pattern": .pattern(try string())
        case "maxItems": .maxItems(try count())
        case "minItems": .minItems(try count())
        case "uniqueItems": .uniqueItems(try boolean())
        case "maxContains": .maxContains(try count())
        case "minContains": .minContains(try count())
        case "maxProperties": .maxProperties(try count())
        case "minProperties": .minProperties(try count())
        case "required": .required(try names(value))
        case "dependentRequired": .dependentRequired(try dependencies())
        default: nil
        }
    }

    func annotation() throws(JSON_Schema.Error) -> JSON_Schema.Keyword? {
        switch name {
        case "format": .format(try string())
        case "contentEncoding": .contentEncoding(try string())
        case "contentMediaType": .contentMediaType(try string())
        case "contentSchema": .contentSchema(try schema())
        case "title": .title(try string())
        case "description": .description(try string())
        case "default": .default(value)
        case "deprecated": .deprecated(try boolean())
        case "readOnly": .readOnly(try boolean())
        case "writeOnly": .writeOnly(try boolean())
        case "examples": .examples(try array())
        default: nil
        }
    }
}

extension JSON_Schema.Keyword.Reader {

    var invalid: JSON_Schema.Error { .keyword(name: name, value: value) }

    func string() throws(JSON_Schema.Error) -> String {
        guard let text = value.string else { throw invalid }
        return text
    }

    func boolean() throws(JSON_Schema.Error) -> Bool {
        guard let flag = value.bool else { throw invalid }
        return flag
    }

    func number() throws(JSON_Schema.Error) -> IETF.RFC.`8259`.Number {
        guard let number = value.number else { throw invalid }
        return number
    }

    func array() throws(JSON_Schema.Error) -> [IETF.RFC.`8259`.Value] {
        guard let array = value.array else { throw invalid }
        return Array(array)
    }

    func positive() throws(JSON_Schema.Error) -> IETF.RFC.`8259`.Number {
        let number = try number()
        guard number.double > 0 else { throw invalid }
        return number
    }

    func count() throws(JSON_Schema.Error) -> Cardinal {
        let number = try number()
        if let unsigned = number.uint64 {
            return Cardinal(unsigned)
        }
        if let integer = number.int64, let unsigned = UInt64(exactly: integer) {
            return Cardinal(unsigned)
        }
        guard number.isFloatingPoint, number.isInteger, let unsigned = UInt64(exactly: number.double) else {
            throw invalid
        }
        return Cardinal(unsigned)
    }

    func uri() throws(JSON_Schema.Error) -> IETF.RFC.`3986`.URI {
        let text = try string()
        do {
            return try IETF.RFC.`3986`.URI(text)
        } catch {
            throw invalid
        }
    }

    func anchor() throws(JSON_Schema.Error) -> String {
        let text = try string()
        guard let first = text.utf8.first,
            Self.isNameStart(first),
            text.utf8.dropFirst().allSatisfy({ Self.isNameStart($0) || Self.isNameRest($0) })
        else {
            throw invalid
        }
        return text
    }

    private static func isNameStart(_ byte: UInt8) -> Bool {
        (UInt8(ascii: "A")...UInt8(ascii: "Z")).contains(byte) || (UInt8(ascii: "a")...UInt8(ascii: "z")).contains(byte)
            || byte == UInt8(ascii: "_")
    }

    private static func isNameRest(_ byte: UInt8) -> Bool {
        (UInt8(ascii: "0")...UInt8(ascii: "9")).contains(byte) || byte == UInt8(ascii: "-") || byte == UInt8(ascii: ".")
    }

    func schema() throws(JSON_Schema.Error) -> JSON_Schema {
        try JSON_Schema(value)
    }

    func schemas() throws(JSON_Schema.Error) -> [JSON_Schema] {
        let elements = try array()
        guard !elements.isEmpty else { throw invalid }
        var schemas: [JSON_Schema] = []
        schemas.reserveCapacity(elements.count)
        for element in elements {
            schemas.append(try JSON_Schema(element))
        }
        return schemas
    }

    func members() throws(JSON_Schema.Error) -> [JSON_Schema.Member] {
        guard let object = value.object else { throw invalid }
        var members: [JSON_Schema.Member] = []
        members.reserveCapacity(object.count)
        for member in object {
            members.append(JSON_Schema.Member(name: member.key, schema: try JSON_Schema(member.value)))
        }
        return members
    }

    func names(_ value: IETF.RFC.`8259`.Value) throws(JSON_Schema.Error) -> [String] {
        guard let array = value.array else { throw invalid }
        var names: [String] = []
        names.reserveCapacity(array.count)
        for element in array {
            guard let name = element.string, !names.contains(name) else { throw invalid }
            names.append(name)
        }
        return names
    }

    func dependencies() throws(JSON_Schema.Error) -> [JSON_Schema.Dependency] {
        guard let object = value.object else { throw invalid }
        var dependencies: [JSON_Schema.Dependency] = []
        dependencies.reserveCapacity(object.count)
        for member in object {
            dependencies.append(JSON_Schema.Dependency(name: member.key, required: try names(member.value)))
        }
        return dependencies
    }

    func vocabularies() throws(JSON_Schema.Error) -> [JSON_Schema.Vocabulary] {
        guard let object = value.object else { throw invalid }
        var vocabularies: [JSON_Schema.Vocabulary] = []
        vocabularies.reserveCapacity(object.count)
        for member in object {
            guard let required = member.value.bool else { throw invalid }
            let uri: IETF.RFC.`3986`.URI
            do {
                uri = try IETF.RFC.`3986`.URI(member.key)
            } catch {
                throw invalid
            }
            vocabularies.append(JSON_Schema.Vocabulary(uri: uri, required: required))
        }
        return vocabularies
    }

    func kinds() throws(JSON_Schema.Error) -> JSON_Schema.Kind.Choice {
        if let text = value.string {
            guard let kind = JSON_Schema.Kind(name: text) else { throw invalid }
            return .one(kind)
        }
        guard let array = value.array else { throw invalid }
        var kinds: [JSON_Schema.Kind] = []
        kinds.reserveCapacity(array.count)
        for element in array {
            guard let text = element.string,
                let kind = JSON_Schema.Kind(name: text),
                !kinds.contains(kind)
            else {
                throw invalid
            }
            kinds.append(kind)
        }
        return .any(kinds)
    }
}
