//
//  SettingsStorage.swift
//  SuperKeyboard
//
//  Created by muge on 2026/4/15.
//

import Foundation

class SettingsStorage {
    
    private let defaults = UserDefaults.standard
    
    // 键名
    private let profileKey = "soundProfile"
    private let volumeKey = "volume"
    private let enabledKey = "isEnabled"
    private let mouseSoundEnabledKey = "mouseSoundEnabled"
    private let launchAtLoginKey = "launchAtLogin"
    
    // 保存设置
    func saveProfile(_ profile: SoundProfileType) {
        defaults.set(profile.rawValue, forKey: profileKey)
    }
    
    func saveVolume(_ volume: Float) {
        defaults.set(volume, forKey: volumeKey)
    }
    
    func saveEnabled(_ enabled: Bool) {
        defaults.set(enabled, forKey: enabledKey)
    }
    
    func saveMouseSoundEnabled(_ enabled: Bool) {
        defaults.set(enabled, forKey: mouseSoundEnabledKey)
    }
    
    func saveLaunchAtLogin(_ enabled: Bool) {
        defaults.set(enabled, forKey: launchAtLoginKey)
    }
    
    // 加载设置
    func loadProfile() -> SoundProfileType {
        if let rawValue = defaults.string(forKey: profileKey), let profile = SoundProfileType(rawValue: rawValue) {
            return profile
        }
        return .keychron // 默认值
    }
    
    func loadVolume() -> Float {
        let volume = defaults.float(forKey: volumeKey)
        return volume > 0 ? volume : 1.0 // 如果音量为 0，返回默认值 1.0
    }
    
    func loadEnabled() -> Bool {
        // 只有当明确存储了 false 时才返回 false，否则返回 true（默认值）
        if defaults.object(forKey: enabledKey) == nil {
            return true
        }
        return defaults.bool(forKey: enabledKey)
    }
    
    func loadMouseSoundEnabled() -> Bool {
        // 只有当明确存储了 false 时才返回 false，否则返回 true（默认值）
        if defaults.object(forKey: mouseSoundEnabledKey) == nil {
            return true
        }
        return defaults.bool(forKey: mouseSoundEnabledKey)
    }
    
    func loadLaunchAtLogin() -> Bool {
        // 只有当明确存储了 true 时才返回 true，否则返回 false（默认值）
        return defaults.bool(forKey: launchAtLoginKey)
    }
}
