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
