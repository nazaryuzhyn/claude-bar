import AppKit
import ClaudeBarCore
import os

/// Brings a session's app forward on a click, and in Terminal and iTerm2 its tab. Nothing runs
/// before the click: the hook noted the app and the tty when the session started.
@MainActor
enum SessionOpener {
    nonisolated private static let logger = Logger(subsystem: "local.claudebar", category: "jump")

    static func open(_ origin: SessionOrigin) {
        // An app that quit took its session with it; neither a script nor Launch Services may
        // start it again.
        guard let url = NSRunningApplication.runningApplications(withBundleIdentifier: origin.host).first?.bundleURL else {
            logger.debug("\(origin.host, privacy: .public) is not running")
            return
        }
        guard let tab = SessionJump.tabScript(for: origin), let task = scriptTask(tab.file) else {
            bringForward(url)
            return
        }
        // The system runs the script in its own process: AppleScript loaded into this one would
        // stay for good, about 12 MB. The first run waits on macOS's Automation prompt.
        task.execute(withAppleEvent: handlerCall(tty: tab.tty)) { result, error in
            let found = result?.booleanValue == true
            let failure = error?.localizedDescription
            Task { @MainActor in
                if let failure {
                    logger.error("Tab script failed: \(failure, privacy: .public)")
                } else if !found {
                    logger.debug("No tab on the session's tty")
                }
                bringForward(url)
            }
        }
    }

    private static func scriptTask(_ file: String) -> NSUserAppleScriptTask? {
        do {
            let folder = try FileManager.default.url(for: .applicationScriptsDirectory, in: .userDomainMask, appropriateFor: nil, create: false)
            return try NSUserAppleScriptTask(url: folder.appendingPathComponent(file))
        } catch {
            logger.error("No tab script \(file, privacy: .public): \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }

    // AppleScript's own codes for calling a handler ('ascr', 'psbr', 'snam'); they are declared
    // in Carbon, which the app does not otherwise need.
    private static let appleScriptSuite: AEEventClass = 0x6173_6372
    private static let subroutineEvent: AEEventID = 0x7073_6272
    private static let subroutineName: AEKeyword = 0x736E_616D

    /// `selectTab(tty)`, sent as AppleScript itself calls a handler: the tty is data, never source.
    private static func handlerCall(tty: String) -> NSAppleEventDescriptor {
        let event = NSAppleEventDescriptor.appleEvent(
            withEventClass: appleScriptSuite,
            eventID: subroutineEvent,
            targetDescriptor: nil,
            returnID: AEReturnID(kAutoGenerateReturnID),
            transactionID: AETransactionID(kAnyTransactionID)
        )
        event.setDescriptor(NSAppleEventDescriptor(string: SessionJump.handler), forKeyword: subroutineName)
        let arguments = NSAppleEventDescriptor.list()
        arguments.insert(NSAppleEventDescriptor(string: tty), at: 0)
        event.setParam(arguments, forKeyword: keyDirectObject)
        return event
    }

    /// Through Launch Services, which may activate another app; a menu bar app asking for it
    /// directly can be refused.
    private static func bringForward(_ url: URL) {
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = true
        NSWorkspace.shared.openApplication(at: url, configuration: configuration) { _, error in
            if let error {
                logger.error("Could not bring \(url.lastPathComponent, privacy: .public) forward: \(error.localizedDescription, privacy: .public)")
            }
        }
    }
}
