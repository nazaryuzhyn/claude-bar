import Foundation

/// The app a session runs in and, in a terminal, the tty Claude Code runs on (`ttys003`).
public struct SessionOrigin: Equatable, Sendable {
    public let host: String
    public let tty: String?
}

/// A script in ClaudeBar's Application Scripts folder and the tty to pass to its handler.
public struct TabScript: Equatable, Sendable {
    public let file: String
    public let tty: String
}

/// A click on a session brings its app forward; Terminal and iTerm2 also get the very tab.
/// The sandboxed app sends no Apple events itself: `install.sh` puts one script per terminal
/// where the system runs it outside the sandbox, in a folder the app can read but not change.
public enum SessionJump {
    /// `selectTab` in both scripts; Apple events name a handler in lower case.
    public static let handler = "selecttab"

    /// Nil for an app without scriptable tabs, or a tty no tab can have.
    public static func tabScript(for origin: SessionOrigin) -> TabScript? {
        guard let tty = origin.tty, tty.wholeMatch(of: /ttys[0-9]+/) != nil else { return nil }
        switch origin.host {
        case "com.apple.Terminal": return TabScript(file: "terminal-tab.applescript", tty: tty)
        case "com.googlecode.iterm2": return TabScript(file: "iterm-tab.applescript", tty: tty)
        default: return nil
        }
    }
}
