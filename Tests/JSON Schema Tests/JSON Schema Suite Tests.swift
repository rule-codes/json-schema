import JSON_Schema
import Testing

extension `JSON Schema Tests`.Test.Integration {

    @Test(arguments: Fixture.Suite.all)
    func `each required case of the 2020-12 test suite passes`(_ fixture: Fixture) throws {
        let cases = try Fixture.Suite.Case.cases(fixture)
        #expect(!cases.isEmpty)
        var wrong: [String] = []
        for suite in cases {
            for test in suite.tests {
                do throws(JSON_Schema.Error) {
                    let failures = try suite.schema.validate(test.data, resources: suite.resources)
                    if failures.isEmpty != test.valid {
                        wrong.append("\(suite.description): \(test.description)")
                    }
                } catch {
                    wrong.append("\(suite.description): \(test.description): \(error)")
                }
            }
        }
        #expect(wrong == [])
    }
}
