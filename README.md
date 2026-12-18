# json-schema

Use this package when you read, write or check a JSON Schema, or validate JSON against one.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/json-schema", branch: "main")`
- `.product(name: "JSON Schema", package: "json-schema")`

## Products

- `JSON Schema` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Laws

- `JSON_Schema` is a schema of the dialect 2020-12: a boolean, or an object whose keywords are `JSON_Schema.Keyword`, one case for each keyword of json-schema.org's Core and Validation documents. The dialect is one target, because a subschema of Core holds Validation keywords and Validation's `contentSchema` holds a schema.
- `JSON_Schema.init(_:)` reads a schema from an `IETF.RFC.`8259`.Value`, and `JSON_Schema.value` writes it back. A schema read from a value writes back the same value: the keywords keep their order and each number keeps its text.
- A keyword neither document defines is read as `JSON_Schema.Keyword.other(name:value:)` and kept as it was written.
- A keyword whose value does not have the form its document gives it throws `JSON_Schema.Error.keyword(name:value:)`; a value that is neither a boolean nor an object, where a schema is wanted, throws `JSON_Schema.Error.schema(_:)`.
- A non-negative integer is a `Cardinal`. It may be written with a zero fraction, such as 2.0, and is written back without one.
- `JSON_Schema.validate(_:resources:)` validates a JSON instance against the schema, by the dialect 2020-12, and gives one `JSON_Schema.Failure` for each keyword that failed: the keyword, where in the instance (`instance`) and where in the schema (`evaluation`), each a `JSON_Schema.Location` that is written as a JSON Pointer. No failures means the instance is valid. The schema `false` fails with no keyword.
- `resources` gives the other schemas that `$ref`, `$dynamicRef` and `$schema` may name, each by its URI. A reference that names no schema throws `JSON_Schema.Error.reference(_:)`; a meta-schema that requires a vocabulary this package does not know throws `JSON_Schema.Error.vocabulary(_:)`; a pattern that is no regular expression throws `JSON_Schema.Error.pattern(_:)`.
- `format` and the content keywords are annotations: they never fail, as the dialect 2020-12 gives by default.
- Each required case of json-schema.org's JSON-Schema-Test-Suite for the dialect 2020-12 passes. The tests hold the suite's files under its MIT licence, with its notice.
