-- ClaudeBar runs this outside its sandbox when a session in Terminal is clicked: it brings
-- forward the tab on the session's tty (such as ttys003) and answers whether it found one.
-- "get" resolves each window and tab once; a bare loop over "windows" looks each one up by
-- position again, and restoring a minimised window changes those positions.
on selectTab(ttyName)
    set device to "/dev/" & ttyName
    tell application id "com.apple.Terminal"
        repeat with w in (get windows)
            -- Not every window has tabs, such as Settings.
            try
                repeat with t in (get tabs of w)
                    if tty of t is device then
                        set miniaturized of w to false
                        set selected tab of w to t
                        set frontmost of w to true
                        return true
                    end if
                end repeat
            end try
        end repeat
    end tell
    return false
end selectTab
