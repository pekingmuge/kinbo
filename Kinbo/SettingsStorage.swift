//
//  SettingsStorage.swift
//  Kinbo
//
//  Created by muge on 2026/4/15.
//

import Foundation

class SettingsStorage {
    
    private let defaults = UserDefaults.standard
    
    // 键名
    private let profileKey = "soundProfile"
    private let keyVolumeKey = "keyVolume"
    private let mouseVolumeKey = "mouseSoundVolume"
    private let mouseProfileKey = "mouseProfile"
    private let launchAtLoginKey = "launchAtLogin"
    private let dynamicVolumeBalancingKey = "dynamicVolumeBalancing"
    private let hasCompletedOnboardingKey = "hasCompletedOnboarding"
    private let visualizationEnabledKey = "visualizationEnabled"
    
    // 基准音量键名
    private let baseSystemVolumeKey = "baseSystemVolume"
    private let baseKeyVolumeKey = "baseKeyVolume"
    private let baseMouseVolumeKey = "baseMouseVolume"
    
    // 保存设置
    func saveProfile(_ profile: SoundProfileType) {
        defaults.set(profile.rawValue, forKey: profileKey)
    }
    
    func saveKeyVolume(_ volume: Float) {
        defaults.set(volume, forKey: keyVolumeKey)
    }
    
    func saveMouseVolume(_ volume: Float) {
        defaults.set(volume, forKey: mouseVolumeKey)
    }
    
    func saveLaunchAtLogin(_ enabled: Bool) {
        defaults.set(enabled, forKey: launchAtLoginKey)
    }
    
    func saveDynamicVolumeBalancing(_ enabled: Bool) {
        defaults.set(enabled, forKey: dynamicVolumeBalancingKey)
    }
    
    func saveMouseProfile(_ profile: String) {
        defaults.set(profile, forKey: mouseProfileKey)
    }
    
    func saveHasCompletedOnboarding(_ completed: Bool) {
        defaults.set(completed, forKey: hasCompletedOnboardingKey)
    }
    
    func saveVisualizationEnabled(_ enabled: Bool) {
        defaults.set(enabled, forKey: visualizationEnabledKey)
    }
    
    func loadVisualizationEnabled() -> Bool {
        if let value = defaults.object(forKey: visualizationEnabledKey) as? Bool {
            return value
        }
        return true
    }
    
    func loadHasCompletedOnboarding() -> Bool {
        return defaults.bool(forKey: hasCompletedOnboardingKey)
    }
    
    // 保存基准音量
    func saveBaseSystemVolume(_ volume: Float) {
        defaults.set(volume, forKey: baseSystemVolumeKey)
    }
    
    func saveBaseKeyVolume(_ volume: Float) {
        defaults.set(volume, forKey: baseKeyVolumeKey)
    }
    
    func saveBaseMouseVolume(_ volume: Float) {
        defaults.set(volume, forKey: baseMouseVolumeKey)
    }
    
    // 加载设置
    func loadProfile() -> SoundProfileType {
        if let rawValue = defaults.string(forKey: profileKey), let profile = SoundProfileType(rawValue: rawValue) {
            return profile
        }
        return .alpaca // 默认值
    }
    
    func loadKeyVolume() -> Float {
        let volume = defaults.float(forKey: keyVolumeKey)
        return volume > 0 ? volume : 1.0 // 如果音量为 0，返回默认值 1.0
    }
    
    func loadMouseVolume() -> Float {
        let volume = defaults.float(forKey: mouseVolumeKey)
        return volume > 0 ? volume : 1.0 // 如果音量为 0，返回默认值 1.0
    }
    
    func loadLaunchAtLogin() -> Bool {
        // 只有当明确存储了 true 时才返回 true，否则返回 false（默认值）
        return defaults.bool(forKey: launchAtLoginKey)
    }
    
    func loadDynamicVolumeBalancing() -> Bool {
        // 默认开启
        if let value = defaults.object(forKey: dynamicVolumeBalancingKey) as? Bool {
            return value
        }
        return true
    }
    
    func loadMouseProfile() -> String {
        if let profile = defaults.string(forKey: mouseProfileKey) {
            return profile
        }
        return "g502x" // 默认值
    }
    
    // 加载基准音量
    func loadBaseSystemVolume() -> Float {
        let volume = defaults.float(forKey: baseSystemVolumeKey)
        return volume > 0 ? volume : 0.5 // 如果没有保存的值，返回默认值 0.5
    }
    
    func loadBaseKeyVolume() -> Float {
        let volume = defaults.float(forKey: baseKeyVolumeKey)
        return volume > 0 ? volume : 1.0 // 如果没有保存的值，返回默认值 1.0
    }
    
    func loadBaseMouseVolume() -> Float {
        let volume = defaults.float(forKey: baseMouseVolumeKey)
        return volume > 0 ? volume : 1.0 // 如果没有保存的值，返回默认值 1.0
    }
}
