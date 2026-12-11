public import W3C

extension W3C.Compositing.Operator {

    @frozen public struct Coefficients<Scalar: BinaryFloatingPoint> {

        public var source: Scalar

        public var backdrop: Scalar

        @inlinable
        public init(source: Scalar, backdrop: Scalar) {
            self.source = source
            self.backdrop = backdrop
        }
    }
}

extension W3C.Compositing.Operator.Coefficients: Sendable where Scalar: Sendable {}
extension W3C.Compositing.Operator.Coefficients: Equatable {}
extension W3C.Compositing.Operator.Coefficients: Hashable {}
