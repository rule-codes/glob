public import Cardinal
internal import Product_Macro

extension Glob {

    @Memberwise
    public struct Options: Sendable, Hashable {

        public var caseInsensitive: Bool = false

        public var dotfiles: Dotfile = .explicit

        public var followSymlinks: Bool = false

        public var depth: Cardinal?

        public var ordering: Ordering = .deterministic

        public var onError: Error.Policy = .fail
    }
}
