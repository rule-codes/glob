#if Parser
    import ASCII
    public import Byte
    import Checkpoint
    public import Cursor

    public import Iterator
    public import Parser

    extension Glob.Pattern {

        public struct Parser<Base: Cursor.`Protocol`>: Swift::Sendable
        where Base: Swift::Sendable, Base.Element == Byte, Base.Failure == Never {

            @inlinable
            public init() {}
        }
    }

    extension Glob.Pattern.Parser: Parser::Parsing {

        public typealias Output = Glob.Pattern

        public typealias Failure = Glob.Error

        public typealias Body = Never

        @inlinable
        public func parse(_ input: inout Base) throws(Glob.Error) -> Glob.Pattern {
            let mark = input.checkpoint
            var bytes: [Swift::UInt8] = []
            while let byte = input.next() {
                bytes.append(byte.bitPattern)
            }
            do throws(Glob.Error) {
                return try Self.compile(bytes)
            } catch {
                input.seek(to: mark)
                throw error
            }
        }

        @usableFromInline
        static func compile(_ bytes: [Swift::UInt8]) throws(Glob.Error) -> Glob.Pattern {
            let patternString = Swift::String(decoding: bytes, as: Swift::UTF8.self)
            let parts = patternString.split(separator: "/", omittingEmptySubsequences: false)
            var compiledSegments: [Glob.Segment] = []
            compiledSegments.reserveCapacity(parts.count)

            for (index, part) in parts.enumerated() {

                if part == "**" {
                    compiledSegments.append(.doubleStar)
                    continue
                }

                let partString = Swift::String(part)

                if !Glob.isPattern(partString) {
                    compiledSegments.append(.literal(Swift::Array(part.utf8)))
                    continue
                }

                let atoms = try Self.parseAtoms(partString, segmentIndex: index)
                compiledSegments.append(.pattern(atoms))
            }

            return Glob.Pattern(
                raw: patternString,
                segments: compiledSegments
            )
        }

        @usableFromInline
        static func parseAtoms(
            _ segment: Swift::String,
            segmentIndex: Swift::Int
        ) throws(Glob.Error) -> [Glob.Atom] {
            var atoms: [Glob.Atom] = []
            atoms.reserveCapacity(segment.utf8.count)
            var literal: [Swift::UInt8] = []
            var iterator = segment.utf8.makeIterator()
            var position = 0

            func flushLiteral() {
                if !literal.isEmpty {
                    atoms.append(.literal(literal))
                    literal = []
                }
            }

            while let byte = iterator.next() {
                if !UTF8.isContinuation(byte) { position += 1 }

                switch byte {
                case ASCII.Character.Graphic.asterisk:
                    flushLiteral()
                    atoms.append(.star)

                case ASCII.Character.Graphic.questionMark:
                    flushLiteral()
                    atoms.append(.question)

                case ASCII.Character.Graphic.leftBracket:
                    flushLiteral()
                    let scalarClass = try parseScalarClass(
                        &iterator,
                        pattern: segment,
                        startPosition: position
                    )
                    atoms.append(.scalar(scalarClass))

                case ASCII.Character.Graphic.reverseSlant:

                    guard let next = iterator.next() else {
                        throw .invalidPattern(
                            pattern: segment,
                            position: position,
                            reason: .unexpectedEnd
                        )
                    }
                    position += 1
                    if literal.isEmpty { literal.reserveCapacity(segment.utf8.count) }
                    literal.append(next)

                default:
                    if literal.isEmpty { literal.reserveCapacity(segment.utf8.count) }
                    literal.append(byte)
                }
            }

            flushLiteral()
            return atoms
        }

        @usableFromInline
        static func value(
            leading lead: Swift::UInt8,
            _ iterator: inout Swift::String.UTF8View.Iterator
        ) -> Swift::UInt32 {
            let length = (~lead).leadingZeroBitCount
            var value = Swift::UInt32(lead & (0xFF >> length))
            for _ in 0..<Swift::max(length - 1, 0) {
                guard let next = iterator.next() else { break }
                value = value << 6 | Swift::UInt32(next & 0x3F)
            }
            return value
        }

        @usableFromInline
        static func parseScalarClass(
            _ iterator: inout Swift::String.UTF8View.Iterator,
            pattern: Swift::String,
            startPosition: Swift::Int
        ) throws(Glob.Error) -> Glob.Scalar.Class {
            var position = startPosition
            var negated = false
            var scalars: Swift::Set<Swift::UInt32> = []
            var ranges: [Swift::ClosedRange<Swift::UInt32>] = []
            var previousScalar: Swift::UInt32? = nil
            var expectingRangeEnd = false

            guard var first = iterator.next() else {
                throw .invalidPattern(
                    pattern: pattern,
                    position: position,
                    reason: .unterminatedClass
                )
            }
            position += 1
            if first == ASCII.Character.Graphic.exclamationPoint || first == ASCII.Character.Graphic.circumflexAccent {
                negated = true
                guard let member = iterator.next() else {
                    throw .invalidPattern(
                        pattern: pattern,
                        position: position,
                        reason: .unterminatedClass
                    )
                }
                position += 1
                first = member
            }
            let firstValue = value(leading: first, &iterator)
            previousScalar = firstValue
            scalars.insert(firstValue)

            while let byte = iterator.next() {
                position += 1

                if byte == ASCII.Character.Graphic.rightBracket {

                    if expectingRangeEnd {

                        scalars.insert(Swift::UInt32(ASCII.Character.Graphic.hyphen))
                    }
                    return Glob.Scalar.Class(
                        negated: negated,
                        ranges: ranges,
                        scalars: scalars
                    )
                }

                if byte == ASCII.Character.Graphic.hyphen && previousScalar != nil {
                    expectingRangeEnd = true
                    continue
                }

                let scalar = value(leading: byte, &iterator)

                if expectingRangeEnd {

                    if let start = previousScalar {
                        guard start <= scalar else {
                            throw .invalidPattern(
                                pattern: pattern,
                                position: position,
                                reason: .invalidRange
                            )
                        }
                        ranges.append(start...scalar)

                        scalars.remove(start)
                    }
                    expectingRangeEnd = false
                    previousScalar = nil
                } else {
                    scalars.insert(scalar)
                    previousScalar = scalar
                }
            }

            throw .invalidPattern(
                pattern: pattern,
                position: position,
                reason: .unterminatedClass
            )
        }
    }
#endif
