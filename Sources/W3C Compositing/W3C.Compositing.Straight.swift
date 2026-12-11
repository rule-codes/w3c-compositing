public import W3C

extension W3C.Compositing {

    @frozen public struct Straight<Scalar: BinaryFloatingPoint> {

        public var color: W3C.Compositing.Color<Scalar>

        public var alpha: Scalar

        @inlinable
        public init(color: W3C.Compositing.Color<Scalar>, alpha: Scalar) {
            self.color = color
            self.alpha = alpha
        }
    }
}

extension W3C.Compositing.Straight: Sendable where Scalar: Sendable {}
extension W3C.Compositing.Straight: Equatable {}
extension W3C.Compositing.Straight: Hashable {}

extension W3C.Compositing.Straight {

    @inlinable
    public static var transparent: Self {
        .init(color: .black, alpha: 0)
    }

    @inlinable
    public init(_ premultiplied: W3C.Compositing.Premultiplied<Scalar>) {
        let alpha = premultiplied.alpha
        self.init(
            color: alpha == 0 ? .black : premultiplied.color.map { $0 / alpha },
            alpha: alpha
        )
    }

    @inlinable
    public func composited(
        over backdrop: Self,
        operator: W3C.Compositing.Operator = .sourceOver,
        blend: W3C.Compositing.BlendMode = .normal,
        coverage: Scalar = 1
    ) -> Self {
        let sourceAlpha = alpha * coverage
        let factor = `operator`.coefficients(source: sourceAlpha, backdrop: backdrop.alpha)
        let mixed = blend.mixed(backdrop: backdrop, source: color)
        let source = sourceAlpha * factor.source
        let destination = backdrop.alpha * factor.backdrop
        return .init(
            .init(
                color: mixed.combined(with: backdrop.color) { source * $0 + destination * $1 },
                alpha: source + destination
            )
        )
    }
}
