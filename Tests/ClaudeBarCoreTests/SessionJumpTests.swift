import Testing
@testable import ClaudeBarCore

struct SessionJumpTests {
    @Test func terminalGetsItsScriptWithTheSessionsTty() {
        #expect(SessionJump.tabScript(for: SessionOrigin(host: "com.apple.Terminal", tty: "ttys003"))
            == TabScript(file: "terminal-tab.applescript", tty: "ttys003"))
    }

    @Test func iTermGetsItsScriptWithTheSessionsTty() {
        #expect(SessionJump.tabScript(for: SessionOrigin(host: "com.googlecode.iterm2", tty: "ttys012"))
            == TabScript(file: "iterm-tab.applescript", tty: "ttys012"))
    }

    @Test func anAppWithoutScriptableTabsOnlyComesForward() {
        #expect(SessionJump.tabScript(for: SessionOrigin(host: "com.jetbrains.PhpStorm", tty: "ttys003")) == nil)
    }

    @Test func noTtyNoTab() {
        #expect(SessionJump.tabScript(for: SessionOrigin(host: "com.apple.Terminal", tty: nil)) == nil)
    }

    /// An ICU `$` would let "ttys003\n" through.
    @Test(arguments: [#"ttys003" then do shell script "id" --"#, "ttys", "/dev/ttys003", "ttys003\n", "console", ""])
    func anythingButATtyNameIsRefused(tty: String) {
        #expect(SessionJump.tabScript(for: SessionOrigin(host: "com.apple.Terminal", tty: tty)) == nil)
    }
}
