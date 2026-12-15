import AppKit
import Sparkle

/// Sparkle auto-update is disabled for this side-by-side personal build so upstream updates cannot overwrite it.
final class Updater: NSObject, SPUStandardUserDriverDelegate {
    static let shared = Updater()
    static let isEnabled = false
    private var controller: SPUStandardUpdaterController?

    func start() {
        guard Self.isEnabled else { return }
        controller = SPUStandardUpdaterController(startingUpdater: true, updaterDelegate: nil, userDriverDelegate: self)
    }

    var updater: SPUUpdater? { controller?.updater }

    @objc func checkForUpdates() {
        guard Self.isEnabled else { return }
        // The update window needs keyboard focus like any normal window.
        if #available(macOS 14, *) { NSApp.activate() } else { NSApp.activate(ignoringOtherApps: true) }
        controller?.checkForUpdates(nil)
    }

    var automaticallyChecks: Bool {
        get { Self.isEnabled ? (updater?.automaticallyChecksForUpdates ?? true) : false }
        set {
            guard Self.isEnabled else { return }
            updater?.automaticallyChecksForUpdates = newValue
        }
    }

    // MARK: Gentle reminders: a background check never throws a window over the user's work.

    var supportsGentleScheduledUpdateReminders: Bool { true }

    func standardUserDriverShouldHandleShowingScheduledUpdate(_ update: SUAppcastItem, andInImmediateFocus immediateFocus: Bool) -> Bool {
        immediateFocus
    }

    func standardUserDriverWillHandleShowingUpdate(_ handleShowingUpdate: Bool, forUpdate update: SUAppcastItem, state: SPUUserUpdateState) {
        guard Self.isEnabled, !handleShowingUpdate, !state.userInitiated else { return }
        Toast.show("\(AppInfo.name)有新版本", detail: update.displayVersionString, actions: [
            .init(title: "查看") { Updater.shared.checkForUpdates() },
        ], duration: 8)
    }
}
