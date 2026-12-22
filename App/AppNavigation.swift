import Foundation

/// Cross-view navigation requests (build 42): the explorer's gear, the Mac menu bar panel and the
/// Home Screen quick actions all land in the single Settings sheet owned by `RootView`.
enum AppNavigation {
    /// Open Settings (profiles + app settings).
    static let openSettings = Notification.Name("com.sdimambro.unraid-drive.openSettings")
    /// Open Settings and present the "Add a profile" form.
    static let addProfile = Notification.Name("com.sdimambro.unraid-drive.addProfile")
    /// Close Settings and show the folders of the current profile.
    static let showFolders = Notification.Name("com.sdimambro.unraid-drive.showFolders")
    /// Close Settings and open the walkthrough (Settings › Support › Help and what's new).
    static let showWalkthrough = Notification.Name("com.sdimambro.unraid-drive.showWalkthrough")
    /// 1.5.9: open the Status page of a server (object: the server id), from the Mac menu bar panel.
    static let showStatus = Notification.Name("com.sdimambro.unraid-drive.showStatus")
    /// 1.5.9 Mac: the Settings window was just opened to add a profile.
    static let addProfileInSettings = Notification.Name("com.sdimambro.unraid-drive.addProfileInSettings")
}
