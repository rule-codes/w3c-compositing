#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import W3C
    import W3C_Compositing

    extension Allocations {

        @Test
        func `Color blend makes no allocation`() {
            let backdrop = W3C.Compositing.Color<Double>(red: 0.2, green: 0.4, blue: 0.6)
            let source = W3C.Compositing.Color<Double>(red: 0.7, green: 0.5, blue: 0.3)
            Self.record(
                "W3C.Compositing.BlendMode.blend(backdrop: W3C.Compositing.Color<Scalar>, source: W3C.Compositing.Color<Scalar>)",
                expected: 0
            ) {
                Benchmark.consume(
                    W3C.Compositing.BlendMode.hue.blend(backdrop: backdrop, source: source)
                )
            }
        }

        @Test
        func `Operator coefficients make no allocation`() {
            Self.record(
                "W3C.Compositing.Operator.coefficients(source:backdrop:)",
                expected: 0
            ) {
                Benchmark.consume(
                    W3C.Compositing.Operator.sourceOver.coefficients(source: 0.5 as Double, backdrop: 0.25)
                )
            }
        }
    }
#endif
