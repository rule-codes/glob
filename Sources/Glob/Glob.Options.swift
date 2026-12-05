public import Cardinal

extension Glob {

    public struct Options: Sendable, Hashable {

        public var caseInsensitive: Bool

        public var dotfiles: Dotfile

        public var followSymlinks: Bool

        public var depth: Cardinal?

        public var ordering: Ordering

        public var onError: Error.Policy

        public init(
            caseInsensitive: Bool = false,
            dotfiles: Dotfile = .explicit,
            followSymlinks: Bool = false,
            depth: Cardinal? = nil,
            ordering: Ordering = .deterministic,
            onError: Error.Policy = .fail
        ) {
            self.caseInsensitive = caseInsensitive
            self.dotfiles = dotfiles
            self.followSymlinks = followSymlinks
            self.depth = depth
            self.ordering = ordering
            self.onError = onError
        }
    }
}

extension Glob.Options {

    @available(*, deprecated, renamed: "depth")
    public var maxDepth: Cardinal? {
        get { depth }
        set { depth = newValue }
    }

    @available(*, deprecated, renamed: "init(caseInsensitive:dotfiles:followSymlinks:depth:ordering:onError:)")
    public init(
        caseInsensitive: Bool = false,
        dotfiles: Dotfile = .explicit,
        followSymlinks: Bool = false,
        maxDepth: Cardinal?,
        ordering: Ordering = .deterministic,
        onError: Error.Policy = .fail
    ) {
        self.init(
            caseInsensitive: caseInsensitive,
            dotfiles: dotfiles,
            followSymlinks: followSymlinks,
            depth: maxDepth,
            ordering: ordering,
            onError: onError
        )
    }

    @available(*, deprecated, message: "rewrite: Glob.Options(depth: Cardinal(UInt($0)))")
    public init(maxDepth: Int) {
        self.init(depth: Cardinal(UInt(maxDepth)))
    }
}
