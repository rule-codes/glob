#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Glob
    import Testing

    extension Allocations {
        static let globInput = [Byte](utf8: "Sources/*.swift")[...]

        @Test
        func `Glob pattern parser init by hand`() {
            Self.record("Glob.Pattern.Parser.init()", expected: 0) {
                Benchmark.consume(Glob.Pattern.Parser<ArraySlice<Byte>>())
            }
        }

        @Test
        func `Glob pattern parser parse by hand`() {
            Self.record("Glob.Pattern.Parser.parse(_:)", expected: 8) {
                var input = Self.globInput
                do throws(Glob.Error) {
                    Benchmark.consume(try Glob.Pattern.Parser<ArraySlice<Byte>>().parse(&input))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Glob pattern parser property by hand`() {
            Self.record("Glob.Pattern.parser", expected: 0) { Benchmark.consume(Glob.Pattern.parser) }
        }

        @Test
        func `Glob pattern init by hand`() {
            Self.record("Glob.Pattern.init(_:)", expected: 7) {
                do throws(Glob.Error) {
                    Benchmark.consume(try Glob.Pattern("Sources/*.swift"))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }

        @Test
        func `Glob pattern parse by hand`() {
            Self.record("Glob.Pattern.parse(_:)", expected: 7) {
                do throws(Glob.Error) {
                    Benchmark.consume(try Glob.Pattern.parse("Sources/*.swift"))
                } catch {
                    Benchmark.consume(error)
                }
            }
        }
    }
#endif
