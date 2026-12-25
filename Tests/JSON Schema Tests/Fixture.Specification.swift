extension Fixture {

    static let specification: [Fixture] = [
        Fixture(
            name: "meta-schema schema",
            text: ##"""
                {
                    "$schema": "https://json-schema.org/draft/2020-12/schema",
                    "$id": "https://json-schema.org/draft/2020-12/schema",
                    "$vocabulary": {
                        "https://json-schema.org/draft/2020-12/vocab/core": true,
                        "https://json-schema.org/draft/2020-12/vocab/applicator": true,
                        "https://json-schema.org/draft/2020-12/vocab/unevaluated": true,
                        "https://json-schema.org/draft/2020-12/vocab/validation": true,
                        "https://json-schema.org/draft/2020-12/vocab/meta-data": true,
                        "https://json-schema.org/draft/2020-12/vocab/format-annotation": true,
                        "https://json-schema.org/draft/2020-12/vocab/content": true
                    },
                    "$dynamicAnchor": "meta",

                    "title": "Core and Validation specifications meta-schema",
                    "allOf": [
                        {"$ref": "meta/core"},
                        {"$ref": "meta/applicator"},
                        {"$ref": "meta/unevaluated"},
                        {"$ref": "meta/validation"},
                        {"$ref": "meta/meta-data"},
                        {"$ref": "meta/format-annotation"},
                        {"$ref": "meta/content"}
                    ],
                    "type": ["object", "boolean"],
                    "$comment": "This meta-schema also defines keywords that have appeared in previous drafts in order to prevent incompatible extensions as they remain in common use.",
                    "properties": {
                        "definitions": {
                            "$comment": "\"definitions\" has been replaced by \"$defs\".",
                            "type": "object",
                            "additionalProperties": { "$dynamicRef": "#meta" },
                            "deprecated": true,
                            "default": {}
                        },
                        "dependencies": {
                            "$comment": "\"dependencies\" has been split and replaced by \"dependentSchemas\" and \"dependentRequired\" in order to serve their differing semantics.",
                            "type": "object",
                            "additionalProperties": {
                                "anyOf": [
                                    { "$dynamicRef": "#meta" },
                                    { "$ref": "meta/validation#/$defs/stringArray" }
                                ]
                            },
                            "deprecated": true,
                            "default": {}
                        },
                        "$recursiveAnchor": {
                            "$comment": "\"$recursiveAnchor\" has been replaced by \"$dynamicAnchor\".",
                            "$ref": "meta/core#/$defs/anchorString",
                            "deprecated": true
                        },
                        "$recursiveRef": {
                            "$comment": "\"$recursiveRef\" has been replaced by \"$dynamicRef\".",
                            "$ref": "meta/core#/$defs/uriReferenceString",
                            "deprecated": true
                        }
                    }
                }
                """##
        ),
        Fixture(
            name: "meta-schema meta/core",
            text: ##"""
                {
                    "$schema": "https://json-schema.org/draft/2020-12/schema",
                    "$id": "https://json-schema.org/draft/2020-12/meta/core",
                    "$dynamicAnchor": "meta",

                    "title": "Core vocabulary meta-schema",
                    "type": ["object", "boolean"],
                    "properties": {
                        "$id": {
                            "$ref": "#/$defs/uriReferenceString",
                            "$comment": "Non-empty fragments not allowed.",
                            "pattern": "^[^#]*#?$"
                        },
                        "$schema": { "$ref": "#/$defs/uriString" },
                        "$ref": { "$ref": "#/$defs/uriReferenceString" },
                        "$anchor": { "$ref": "#/$defs/anchorString" },
                        "$dynamicRef": { "$ref": "#/$defs/uriReferenceString" },
                        "$dynamicAnchor": { "$ref": "#/$defs/anchorString" },
                        "$vocabulary": {
                            "type": "object",
                            "propertyNames": { "$ref": "#/$defs/uriString" },
                            "additionalProperties": {
                                "type": "boolean"
                            }
                        },
                        "$comment": {
                            "type": "string"
                        },
                        "$defs": {
                            "type": "object",
                            "additionalProperties": { "$dynamicRef": "#meta" }
                        }
                    },
                    "$defs": {
                        "anchorString": {
                            "type": "string",
                            "pattern": "^[A-Za-z_][-A-Za-z0-9._]*$"
                        },
                        "uriString": {
                            "type": "string",
                            "format": "uri"
                        },
                        "uriReferenceString": {
                            "type": "string",
                            "format": "uri-reference"
                        }
                    }
                }
                """##
        ),
        Fixture(
            name: "meta-schema meta/applicator",
            text: ##"""
                {
                    "$schema": "https://json-schema.org/draft/2020-12/schema",
                    "$id": "https://json-schema.org/draft/2020-12/meta/applicator",
                    "$dynamicAnchor": "meta",

                    "title": "Applicator vocabulary meta-schema",
                    "type": ["object", "boolean"],
                    "properties": {
                        "prefixItems": { "$ref": "#/$defs/schemaArray" },
                        "items": { "$dynamicRef": "#meta" },
                        "contains": { "$dynamicRef": "#meta" },
                        "additionalProperties": { "$dynamicRef": "#meta" },
                        "properties": {
                            "type": "object",
                            "additionalProperties": { "$dynamicRef": "#meta" },
                            "default": {}
                        },
                        "patternProperties": {
                            "type": "object",
                            "additionalProperties": { "$dynamicRef": "#meta" },
                            "propertyNames": { "format": "regex" },
                            "default": {}
                        },
                        "dependentSchemas": {
                            "type": "object",
                            "additionalProperties": { "$dynamicRef": "#meta" },
                            "default": {}
                        },
                        "propertyNames": { "$dynamicRef": "#meta" },
                        "if": { "$dynamicRef": "#meta" },
                        "then": { "$dynamicRef": "#meta" },
                        "else": { "$dynamicRef": "#meta" },
                        "allOf": { "$ref": "#/$defs/schemaArray" },
                        "anyOf": { "$ref": "#/$defs/schemaArray" },
                        "oneOf": { "$ref": "#/$defs/schemaArray" },
                        "not": { "$dynamicRef": "#meta" }
                    },
                    "$defs": {
                        "schemaArray": {
                            "type": "array",
                            "minItems": 1,
                            "items": { "$dynamicRef": "#meta" }
                        }
                    }
                }
                """##
        ),
        Fixture(
            name: "meta-schema meta/unevaluated",
            text: ##"""
                {
                    "$schema": "https://json-schema.org/draft/2020-12/schema",
                    "$id": "https://json-schema.org/draft/2020-12/meta/unevaluated",
                    "$dynamicAnchor": "meta",

                    "title": "Unevaluated applicator vocabulary meta-schema",
                    "type": ["object", "boolean"],
                    "properties": {
                        "unevaluatedItems": { "$dynamicRef": "#meta" },
                        "unevaluatedProperties": { "$dynamicRef": "#meta" }
                    }
                }
                """##
        ),
        Fixture(
            name: "meta-schema meta/validation",
            text: ##"""
                {
                    "$schema": "https://json-schema.org/draft/2020-12/schema",
                    "$id": "https://json-schema.org/draft/2020-12/meta/validation",
                    "$dynamicAnchor": "meta",

                    "title": "Validation vocabulary meta-schema",
                    "type": ["object", "boolean"],
                    "properties": {
                        "type": {
                            "anyOf": [
                                { "$ref": "#/$defs/simpleTypes" },
                                {
                                    "type": "array",
                                    "items": { "$ref": "#/$defs/simpleTypes" },
                                    "minItems": 1,
                                    "uniqueItems": true
                                }
                            ]
                        },
                        "const": true,
                        "enum": {
                            "type": "array",
                            "items": true
                        },
                        "multipleOf": {
                            "type": "number",
                            "exclusiveMinimum": 0
                        },
                        "maximum": {
                            "type": "number"
                        },
                        "exclusiveMaximum": {
                            "type": "number"
                        },
                        "minimum": {
                            "type": "number"
                        },
                        "exclusiveMinimum": {
                            "type": "number"
                        },
                        "maxLength": { "$ref": "#/$defs/nonNegativeInteger" },
                        "minLength": { "$ref": "#/$defs/nonNegativeIntegerDefault0" },
                        "pattern": {
                            "type": "string",
                            "format": "regex"
                        },
                        "maxItems": { "$ref": "#/$defs/nonNegativeInteger" },
                        "minItems": { "$ref": "#/$defs/nonNegativeIntegerDefault0" },
                        "uniqueItems": {
                            "type": "boolean",
                            "default": false
                        },
                        "maxContains": { "$ref": "#/$defs/nonNegativeInteger" },
                        "minContains": {
                            "$ref": "#/$defs/nonNegativeInteger",
                            "default": 1
                        },
                        "maxProperties": { "$ref": "#/$defs/nonNegativeInteger" },
                        "minProperties": { "$ref": "#/$defs/nonNegativeIntegerDefault0" },
                        "required": { "$ref": "#/$defs/stringArray" },
                        "dependentRequired": {
                            "type": "object",
                            "additionalProperties": {
                                "$ref": "#/$defs/stringArray"
                            }
                        }
                    },
                    "$defs": {
                        "nonNegativeInteger": {
                            "type": "integer",
                            "minimum": 0
                        },
                        "nonNegativeIntegerDefault0": {
                            "$ref": "#/$defs/nonNegativeInteger",
                            "default": 0
                        },
                        "simpleTypes": {
                            "enum": [
                                "array",
                                "boolean",
                                "integer",
                                "null",
                                "number",
                                "object",
                                "string"
                            ]
                        },
                        "stringArray": {
                            "type": "array",
                            "items": { "type": "string" },
                            "uniqueItems": true,
                            "default": []
                        }
                    }
                }
                """##
        ),
        Fixture(
            name: "meta-schema meta/meta-data",
            text: ##"""
                {
                    "$schema": "https://json-schema.org/draft/2020-12/schema",
                    "$id": "https://json-schema.org/draft/2020-12/meta/meta-data",
                    "$dynamicAnchor": "meta",

                    "title": "Meta-data vocabulary meta-schema",

                    "type": ["object", "boolean"],
                    "properties": {
                        "title": {
                            "type": "string"
                        },
                        "description": {
                            "type": "string"
                        },
                        "default": true,
                        "deprecated": {
                            "type": "boolean",
                            "default": false
                        },
                        "readOnly": {
                            "type": "boolean",
                            "default": false
                        },
                        "writeOnly": {
                            "type": "boolean",
                            "default": false
                        },
                        "examples": {
                            "type": "array",
                            "items": true
                        }
                    }
                }
                """##
        ),
        Fixture(
            name: "meta-schema meta/format-annotation",
            text: ##"""
                {
                    "$schema": "https://json-schema.org/draft/2020-12/schema",
                    "$id": "https://json-schema.org/draft/2020-12/meta/format-annotation",
                    "$dynamicAnchor": "meta",

                    "title": "Format vocabulary meta-schema for annotation results",
                    "type": ["object", "boolean"],
                    "properties": {
                        "format": { "type": "string" }
                    }
                }
                """##
        ),
        Fixture(
            name: "meta-schema meta/content",
            text: ##"""
                {
                    "$schema": "https://json-schema.org/draft/2020-12/schema",
                    "$id": "https://json-schema.org/draft/2020-12/meta/content",
                    "$dynamicAnchor": "meta",

                    "title": "Content vocabulary meta-schema",

                    "type": ["object", "boolean"],
                    "properties": {
                        "contentEncoding": { "type": "string" },
                        "contentMediaType": { "type": "string" },
                        "contentSchema": { "$dynamicRef": "#meta" }
                    }
                }
                """##
        ),
        Fixture(
            name: "Core example 1",
            text: ##"""
                {
                    "title": "root",
                    "items": {
                        "title": "array item"
                    }
                }
                """##
        ),
        Fixture(
            name: "Core example 2",
            text: ##"""
                {
                    "type": ["string", "null"],
                    "maxLength": 255
                }
                """##
        ),
        Fixture(
            name: "Core example 3",
            text: ##"""
                {
                    "oneOf": [
                        {
                            "title": "Integer Value",
                            "type": "integer"
                        },
                        {
                            "title": "String Value",
                            "type": "string"
                        }
                    ]
                }
                """##
        ),
        Fixture(
            name: "Core example 4",
            text: ##"""
                {
                    "type": "array",
                    "items": { "$ref": "#/$defs/positiveInteger" },
                    "$defs": {
                        "positiveInteger": {
                            "type": "integer",
                            "exclusiveMinimum": 0
                        }
                    }
                }
                """##
        ),
        Fixture(
            name: "Core example 5",
            text: ##"""
                {
                    "$id": "https://example.net/root.json",
                    "items": {
                        "type": "array",
                        "items": { "$ref": "#item" }
                    },
                    "$defs": {
                        "single": {
                            "$anchor": "item",
                            "type": "object",
                            "additionalProperties": { "$ref": "other.json" }
                        }
                    }
                }
                """##
        ),
        Fixture(
            name: "Core example 6",
            text: ##"""
                {
                    "$id": "https://example.com/foo",
                    "items": {
                        "$id": "https://example.com/bar",
                        "additionalProperties": { }
                    }
                }
                """##
        ),
        Fixture(
            name: "Core example 7",
            text: ##"""
                {
                    "$id": "https://example.com/root.json",
                    "$defs": {
                        "A": { "$anchor": "foo" },
                        "B": {
                            "$id": "other.json",
                            "$defs": {
                                "X": { "$anchor": "bar" },
                                "Y": {
                                    "$id": "t/inner.json",
                                    "$anchor": "bar"
                                }
                            }
                        },
                        "C": {
                            "$id": "urn:uuid:ee564b8a-7a87-4125-8c96-e9f123d6766f"
                        }
                    }
                }
                """##
        ),
        Fixture(
            name: "Core example 8",
            text: ##"""
                {
                  "$schema": "https://json-schema.org/draft/2020-12/schema",
                  "$id": "https://example.com/meta/general-use-example",
                  "$dynamicAnchor": "meta",
                  "$vocabulary": {
                    "https://json-schema.org/draft/2020-12/vocab/core": true,
                    "https://json-schema.org/draft/2020-12/vocab/applicator": true,
                    "https://json-schema.org/draft/2020-12/vocab/validation": true,
                    "https://example.com/vocab/example-vocab": true
                  },
                  "allOf": [
                    {"$ref": "https://json-schema.org/draft/2020-12/meta/core"},
                    {"$ref": "https://json-schema.org/draft/2020-12/meta/applicator"},
                    {"$ref": "https://json-schema.org/draft/2020-12/meta/validation"},
                    {"$ref": "https://example.com/meta/example-vocab"}
                  ],
                  "patternProperties": {
                    "^unevaluated": false
                  },
                  "properties": {
                    "localKeyword": {
                      "$comment": "Not in vocabulary, but validated if used",
                      "type": "string"
                    }
                  }
                }
                """##
        ),
        Fixture(
            name: "Core example 9",
            text: ##"""
                {
                    "$id": "https://example.com/foo",
                    "items": {
                        "$ref": "bar"
                    }
                }
                """##
        ),
        Fixture(
            name: "Core example 10",
            text: ##"""
                {
                    "$id": "https://example.com/bar",
                    "additionalProperties": { }
                }
                """##
        ),
        Fixture(
            name: "Core example 11",
            text: ##"""
                {
                  "$id": "https://example.com/polygon",
                  "$schema": "https://json-schema.org/draft/2020-12/schema",
                  "$defs": {
                    "point": {
                      "type": "object",
                      "properties": {
                        "x": { "type": "number" },
                        "y": { "type": "number" }
                      },
                      "additionalProperties": false,
                      "required": [ "x", "y" ]
                    }
                  },
                  "type": "array",
                  "items": { "$ref": "#/$defs/point" },
                  "minItems": 3
                }
                """##
        ),
        Fixture(
            name: "Validation example 1",
            text: ##"""
                {
                    "type": "string",
                    "contentEncoding": "base64",
                    "contentMediaType": "image/png"
                }
                """##
        ),
        Fixture(
            name: "Validation example 2",
            text: ##"""
                {
                    "type": "string",
                    "contentMediaType": "text/html"
                }
                """##
        ),
        Fixture(
            name: "Validation example 3",
            text: ##"""
                {
                    "type": "string",
                    "contentMediaType": "application/jwt",
                    "contentSchema": {
                        "type": "array",
                        "minItems": 2,
                        "prefixItems": [
                            {
                                "const": {
                                    "typ": "JWT",
                                    "alg": "HS256"
                                }
                            },
                            {
                                "type": "object",
                                "required": ["iss", "exp"],
                                "properties": {
                                    "iss": {"type": "string"},
                                    "exp": {"type": "integer"}
                                }
                            }
                        ]
                    }
                }
                """##
        ),
    ]
}
