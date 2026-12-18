extension JSON_Schema {

    struct Outcome {

        var failures: [JSON_Schema.Failure] = []

        var properties: Set<String> = []

        var items: Set<Int> = []
    }
}

extension JSON_Schema.Outcome {

    var valid: Bool { failures.isEmpty }

    mutating func absorb(_ other: Self) {
        failures += other.failures
        guard other.valid else { return }
        properties.formUnion(other.properties)
        items.formUnion(other.items)
    }

    mutating func annotate(_ other: Self) {
        guard other.valid else { return }
        properties.formUnion(other.properties)
        items.formUnion(other.items)
    }
}
