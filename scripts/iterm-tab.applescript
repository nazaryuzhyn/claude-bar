-- ClaudeBar runs this outside its sandbox when a session in iTerm2 is clicked: it brings
-- forward the session on the session's tty (such as ttys003) and answers whether it found one.
-- "get" resolves each window, tab and session once; a bare loop looks each one up by position
-- again, and selecting a window changes those positions.
on selectTab(ttyName)
    set device to "/dev/" & ttyName
    tell application id "com.googlecode.iterm2"
        repeat with w in (get windows)
            repeat with t in (get tabs of w)
                repeat with s in (get sessions of t)
                    if tty of s is device then
                        select w
                        select t
                        select s
                        return true
                    end if
                end repeat
            end repeat
        end repeat
    end tell
    return false
end selectTab
