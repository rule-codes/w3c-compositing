public import W3C

extension W3C.Compositing {

    public struct Premultiplied<Scalar: BinaryFloatingPoint> {

        public var color: W3C.Compositing.Color<Scalar>

        public var alpha: Scalar

        @inlinable
        public init(color: W3C.Compositing.Color<Scalar>, alpha: Scalar) {
            self.color = color
            self.alpha = alpha
        }
    }
}

extension W3C.Compositing.Premultiplied: Sendable where Scalar: Sendable {}
extension W3C.Compositing.Premultiplied: Equatable {}
extension W3C.Compositing.Premultiplied: Hashable {}

extension W3C.Compositing.Premultiplied {

    @inlinable
    public static var transparent: Self {
        .init(color: .black, alpha: 0)
    }

    @inlinable
    public init(_ straight: W3C.Compositing.Straight<Scalar>) {
        let alpha = straight.alpha
        self.init(color: straight.color.map { $0 * alpha }, alpha: alpha)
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
        let source: W3C.Compositing.Color<Scalar>
        if blend == .normal {
            source = color.map { $0 * coverage * factor.source }
        } else {
            let mixed = blend.mixed(backdrop: .init(backdrop), source: W3C.Compositing.Straight(self).color)
            source = mixed.map { $0 * sourceAlpha * factor.source }
        }
        return .init(
            color: source.combined(with: backdrop.color) { $0 + factor.backdrop * $1 },
            alpha: sourceAlpha * factor.source + backdrop.alpha * factor.backdrop
        )
    }

    /// The value `parameter` of the way from this one to `other`: every color component and the alpha move
    /// along a straight line, as CSS Color 4 interpolates colors that carry alpha.
    @inlinable
    public func interpolated(to other: Self, at parameter: Scalar) -> Self {
        .init(
            color: color.combined(with: other.color) { $0 + ($1 - $0) * parameter },
            alpha: alpha + (other.alpha - alpha) * parameter
        )
    }
}
