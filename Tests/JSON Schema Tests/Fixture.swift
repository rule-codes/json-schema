import JSON_Schema
import Testing

struct Fixture: Sendable, CustomTestStringConvertible {
    let name: String
    let text: String

    var testDescription: String { name }
}

extension Fixture {

    func value() throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value {
        try Self.parse(text)
    }

    static func text(_ value: IETF.RFC.`8259`.Value) -> String {
        String(decoding: IETF.RFC.`8259`.Encode.encode(value), as: UTF8.self)
    }

    static func parse(_ text: String) throws(IETF.RFC.`8259`.Error) -> IETF.RFC.`8259`.Value {
        try IETF.RFC.`8259`.Decode.parse([Byte](utf8: text))
    }

    static func failure(_ value: IETF.RFC.`8259`.Value) -> JSON_Schema.Error? {
        do throws(JSON_Schema.Error) {
            _ = try JSON_Schema(value)
            return nil
        } catch {
            return error
        }
    }
}
