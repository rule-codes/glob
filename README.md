# glob

Use this package when you need a glob pattern as a value: to compile pattern text such as Sources/**/*.swift into path segments, to tell pattern text from a plain path with Glob.isPattern(_:), or to carry Glob.Options and Glob.Error between the code that writes a pattern and the code that applies it.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/glob", branch: "main")`
- `.product(name: "Glob", package: "glob")`

## Products

- `Glob` (library)

## Traits

- `Parser`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Glob

- `Glob` (enum)
- `Glob.Atom` (enum)
- `Glob.Error` (enum)
- `Glob.Error.IO` (enum)
- `Glob.Error.Parse` (enum)
- `Glob.Options` (struct)
- `Glob.Options.Dotfile` (enum)
- `Glob.Options.Error` (enum)
- `Glob.Options.Error.Policy` (enum)
- `Glob.Options.Ordering` (enum)
- `Glob.Pattern` (struct)
- `Glob.Pattern.Parser` (struct)
- `Glob.Pattern.Parser.Body` (typealias)
- `Glob.Pattern.Parser.Failure` (typealias)
- `Glob.Pattern.Parser.Output` (typealias)
- `Glob.Scalar` (enum)
- `Glob.Scalar.Class` (struct)
- `Glob.Segment` (enum)
