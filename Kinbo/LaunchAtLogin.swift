import Cocoa
import ServiceManagement

class LaunchAtLogin {
    
    static let shared = LaunchAtLogin()
    
    private let bundleIdentifier = Bundle.main.bundleIdentifier ?? "com.mugesoft.kinbo"
    private let launchAtLoginKey = "LaunchAtLogin"
    
    private init() {}
    
    func isEnabled() -> Bool {
        if #available(macOS 13.0, *) {
            return SMAppService.mainApp.status == .enabled
        } else {
            return UserDefaults.standard.bool(forKey: launchAtLoginKey)
        }
    }
    
    func setEnabled(_ enabled: Bool) {
        UserDefaults.standard.set(enabled, forKey: launchAtLoginKey)
        
        if #available(macOS 13.0, *) {
            do {
                if enabled {
                    try SMAppService.mainApp.register()
                } else {
                    try SMAppService.mainApp.unregister()
                }
            } catch {
                print("Failed to \(enabled ? "enable" : "disable") launch at login: \(error)")
            }
        } else {
            SMLoginItemSetEnabled(bundleIdentifier as CFString, enabled)
        }
    }
    
    func enableIfNeeded() {
        if UserDefaults.standard.object(forKey: launchAtLoginKey) == nil {
            UserDefaults.standard.set(true, forKey: launchAtLoginKey)
            setEnabled(true)
        }
    }
}
