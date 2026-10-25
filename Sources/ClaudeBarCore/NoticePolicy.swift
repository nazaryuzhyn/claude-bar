import Foundation

public enum NoticePolicy {
    /// No banner while the app the session runs in is in front: the user is most likely
    /// looking at it. Only the app is known, not its window, so a session in another
    /// window of that app is held back too; its sound still plays.
    public static func showsBanner(host: String?, frontmost: String?) -> Bool {
        guard let host, let frontmost else { return true }
        return host != frontmost
    }

    private static let sessionPrefix = "session:"

    /// A session's banner id: a newer banner of the session replaces its older one.
    public static func noticeID(session: String) -> String {
        sessionPrefix + session
    }

    /// The session a banner belongs to; nil for any other banner, such as a limit warning.
    public static func session(ofNoticeID id: String) -> String? {
        id.hasPrefix(sessionPrefix) ? String(id.dropFirst(sessionPrefix.count)) : nil
    }
}
