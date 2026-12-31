# w3c-compositing

An independent implementation of W3C Compositing. Not affiliated with, endorsed by or certified by the W3C.

Use this package when you lay one colour over another as the W3C Compositing and Blending Level 1 specification says: the Porter-Duff operators that decide how much of the source and of the backdrop remain, and the blend modes that mix their colours where they overlap.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

Only this package's own tests cover it: no public test program and no public test data does.

## Install

- `.package(url: "https://github.com/rule-codes/w3c-compositing", branch: "main")`
- `.product(name: "W3C Compositing", package: "w3c-compositing")`

## Products

- `W3C Compositing` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### W3C_Compositing

- `W3C.Compositing` (enum)
- `W3C.Compositing.BlendMode` (enum)
- `W3C.Compositing.Color` (struct)
- `W3C.Compositing.Operator` (enum)
- `W3C.Compositing.Operator.Coefficients` (struct)
- `W3C.Compositing.Premultiplied` (struct)
- `W3C.Compositing.Straight` (struct)
