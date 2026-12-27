public import W3C

extension W3C.Compositing.BlendMode {

    @inlinable
    public var isSeparable: Bool {
        switch self {
        case .hue, .saturation, .color, .luminosity: false
        default: true
        }
    }

    @inlinable
    public func blend<Scalar: BinaryFloatingPoint>(backdrop: Scalar, source: Scalar) -> Scalar? {
        isSeparable ? separable(backdrop: backdrop, source: source) : nil
    }

    @inlinable
    func separable<Scalar: BinaryFloatingPoint>(backdrop: Scalar, source: Scalar) -> Scalar {
        let result: Scalar
        switch self {
        case .normal, .hue, .saturation, .color, .luminosity:
            result = source

        case .multiply:
            result = backdrop * source

        case .screen:
            result = backdrop + source - backdrop * source

        case .overlay:
            result = Self.hardLight(backdrop: source, source: backdrop)

        case .darken:
            result = min(backdrop, source)

        case .lighten:
            result = max(backdrop, source)

        case .colorDodge:
            result =
                if backdrop == 0 {
                    0
                } else if source == 1 {
                    1
                } else {
                    min(1, backdrop / (1.0 - source))
                }

        case .colorBurn:
            result =
                if backdrop == 1 {
                    1
                } else if source == 0 {
                    0
                } else {
                    1.0 - min(1, (1.0 - backdrop) / source)
                }

        case .hardLight:
            result = Self.hardLight(backdrop: backdrop, source: source)

        case .softLight:
            if source <= 0.5 {
                result = backdrop - (1.0 - 2.0 * source) * backdrop * (1.0 - backdrop)
            } else {
                let lightened =
                    if backdrop <= 0.25 {
                        ((16.0 * backdrop - 12.0) * backdrop + 4.0) * backdrop
                    } else {
                        backdrop.squareRoot()
                    }
                result = backdrop + (2.0 * source - 1.0) * (lightened - backdrop)
            }

        case .difference:
            result = (backdrop - source).magnitude

        case .exclusion:
            result = backdrop + source - 2.0 * backdrop * source
        }
        return Self.clamped(result)
    }

    @inlinable
    public func blend<Scalar>(
        backdrop: W3C.Compositing.Color<Scalar>,
        source: W3C.Compositing.Color<Scalar>
    ) -> W3C.Compositing.Color<Scalar> {
        let result: W3C.Compositing.Color<Scalar>
        switch self {
        case .hue:
            result = source.saturation(backdrop.saturation).luminosity(backdrop.luminosity)

        case .saturation:
            result = backdrop.saturation(source.saturation).luminosity(backdrop.luminosity)

        case .color:
            result = source.luminosity(backdrop.luminosity)

        case .luminosity:
            result = backdrop.luminosity(source.luminosity)

        default:
            return backdrop.combined(with: source) { separable(backdrop: $0, source: $1) }
        }
        return result.map { Self.clamped($0) }
    }
}

extension W3C.Compositing.BlendMode {

    @inlinable
    func mixed<Scalar>(
        backdrop: W3C.Compositing.Straight<Scalar>,
        source: W3C.Compositing.Color<Scalar>
    ) -> W3C.Compositing.Color<Scalar> {
        guard self != .normal else { return source }
        let blended = blend(backdrop: backdrop.color, source: source)
        return source.combined(with: blended) { (1.0 - backdrop.alpha) * $0 + backdrop.alpha * $1 }
    }

    @inlinable
    static func hardLight<Scalar: BinaryFloatingPoint>(backdrop: Scalar, source: Scalar) -> Scalar {
        if source <= 0.5 {
            backdrop * (2.0 * source)
        } else {
            backdrop + (2.0 * source - 1.0) - backdrop * (2.0 * source - 1.0)
        }
    }

    @inlinable
    static func clamped<Scalar: BinaryFloatingPoint>(_ value: Scalar) -> Scalar {
        min(1, max(0, value))
    }
}
