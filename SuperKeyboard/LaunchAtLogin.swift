import Cocoa
import ServiceManagement

class LaunchAtLogin {
    
    static let shared = LaunchAtLogin()
    
    private let bundleIdentifier = Bundle.main.bundleIdentifier ?? "com.mugesoft.SuperKeyboard"
    
    private init() {}
    
    func isEnabled() -> Bool {
        if #available(macOS 13.0, *) {
            do {
                return try SMAppService.mainApp.status == .enabled
            } catch {
                print("Failed to get launch at login status: \(error)")
                return false
            }
        } else {
            return SMLoginItemSetEnabled(bundleIdentifier as CFString, false)
        }
    }
    
    func setEnabled(_ enabled: Bool) {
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
}
