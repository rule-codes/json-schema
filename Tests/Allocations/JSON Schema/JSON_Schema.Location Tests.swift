#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import JSON_Schema
    import Testing

    extension Allocations {
        @Test
        func `JSON_Schema.Location.appending(_:) builds the appended tokens`() {
            // CEILING: the returned location holds its own array of tokens.
            let location = JSON_Schema.Location()
            Self.record("JSON_Schema.Location.appending(_:)", expected: 1) { Benchmark.consume(location.appending("a")) }
        }
    }
#endif
