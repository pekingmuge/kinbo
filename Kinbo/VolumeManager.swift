//
//  VolumeManager.swift
//  Kinbo
//
//  Created by muge on 2026/4/20.
//

import Cocoa
import CoreAudio

class VolumeManager {
    
    static let shared = VolumeManager()
    
    static let volumeChangedNotification = Notification.Name("VolumeManagerVolumeChanged")
    
    private var baseSystemVolume: Float = 0.5
    private var baseKeyVolume: Float = 0.0
    private var baseMouseVolume: Float = 0.0
    private var isMonitoring = false
    private var isEnabled = true
    private var audioDeviceId: AudioDeviceID = 0
    private var checkTimer: Timer?
    private var volumeListenerBlock: AudioObjectPropertyListenerBlock?
    private var deviceListenerBlock: AudioObjectPropertyListenerBlock?
    
    typealias VolumeChangeCallback = (_ keyVolume: Float, _ mouseVolume: Float) -> Void
    private var volumeChangeCallback: VolumeChangeCallback?
    
    private init() {}
    
    func startMonitoring(initialKeyVolume: Float, initialMouseVolume: Float, callback: VolumeChangeCallback?) {
        guard !isMonitoring else { return }
        
        baseSystemVolume = getSystemVolume()
        baseKeyVolume = initialKeyVolume
        baseMouseVolume = initialMouseVolume
        volumeChangeCallback = callback
        isMonitoring = true
        
        // 注册 Core Audio 属性监听器
        registerAudioPropertyListeners()
        
        // 同时使用定时器轮询作为备份，确保在所有 macOS 版本上都能可靠地监听到系统音量变化
        // 将间隔调整为 1.0s，减少系统资源消耗
        let timer = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.checkVolumeChange()
        }
        checkTimer = timer
        RunLoop.main.add(timer, forMode: .common)
    }
    
    func stopMonitoring() {
        isMonitoring = false
        // 移除 Core Audio 属性监听器
        unregisterAudioPropertyListeners()
        // 停止定时器
        checkTimer?.invalidate()
        checkTimer = nil
    }
    
    private func registerAudioPropertyListeners() {
        // 注册默认输出设备变化监听
        registerDefaultOutputDeviceListener()
        // 注册音量变化监听
        registerVolumeListener()
    }
    
    private func unregisterAudioPropertyListeners() {
        // 移除音量变化监听
        unregisterVolumeListener()
        // 移除默认输出设备变化监听
        unregisterDefaultOutputDeviceListener()
        audioDeviceId = 0
    }
    
    private func registerDefaultOutputDeviceListener() {
        // 监听默认输出设备变化
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultOutputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        
        // 使用 AudioObjectAddPropertyListenerBlock 替代 AudioObjectAddPropertyListener
        // 这种方式更可靠，且避免了 closure 不匹配的问题
        deviceListenerBlock = { [weak self] (inObjectID: AudioObjectID, inAddresses: UnsafePointer<AudioObjectPropertyAddress>) in
            // 当默认输出设备变化时，重新注册音量监听
            self?.unregisterVolumeListener()
            self?.registerVolumeListener()
        }
        
        AudioObjectAddPropertyListenerBlock(
            AudioObjectID(kAudioObjectSystemObject),
            &propertyAddress,
            DispatchQueue.main,
            deviceListenerBlock!
        )
    }
    
    private func unregisterDefaultOutputDeviceListener() {
        guard let deviceListenerBlock = deviceListenerBlock else { return }
        
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultOutputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        
        AudioObjectRemovePropertyListenerBlock(
            AudioObjectID(kAudioObjectSystemObject),
            &propertyAddress,
            DispatchQueue.main,
            deviceListenerBlock
        )
        
        self.deviceListenerBlock = nil
    }
    
    private func registerVolumeListener() {
        // 获取默认输出设备
        var propertySize = UInt32(MemoryLayout<AudioDeviceID>.size)
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultOutputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        
        let status = AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &propertyAddress,
            0,
            nil,
            &propertySize,
            &audioDeviceId
        )
        
        guard status == noErr && audioDeviceId != 0 else { return }
        
        // 监听音量变化
        // 使用 kAudioDevicePropertyVolumeScalar 作为监听 Selector
        // 虽然在某些 macOS 版本上可能不够可靠，但结合定时器轮询作为备份，确保系统音量变化能够被捕获
        propertyAddress.mSelector = kAudioDevicePropertyVolumeScalar
        propertyAddress.mScope = kAudioDevicePropertyScopeOutput
        propertyAddress.mElement = kAudioObjectPropertyElementMain
        
        // 使用 AudioObjectAddPropertyListenerBlock 替代 AudioObjectAddPropertyListener
        volumeListenerBlock = { [weak self] (inObjectID: AudioObjectID, inAddresses: UnsafePointer<AudioObjectPropertyAddress>) in
            self?.checkVolumeChange()
        }
        
        AudioObjectAddPropertyListenerBlock(
            audioDeviceId,
            &propertyAddress,
            DispatchQueue.main,
            volumeListenerBlock!
        )
    }
    
    private func unregisterVolumeListener() {
        guard audioDeviceId != 0, let volumeListenerBlock = volumeListenerBlock else { return }
        
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyVolumeScalar,
            mScope: kAudioDevicePropertyScopeOutput,
            mElement: kAudioObjectPropertyElementMain
        )
        
        AudioObjectRemovePropertyListenerBlock(
            audioDeviceId,
            &propertyAddress,
            DispatchQueue.main,
            volumeListenerBlock
        )
        
        self.volumeListenerBlock = nil
    }
    
    func updateBaseVolumes(keyVolume: Float, mouseVolume: Float) {
        baseSystemVolume = getSystemVolume()
        baseKeyVolume = keyVolume
        baseMouseVolume = mouseVolume
    }
    
    func setEnabled(_ enabled: Bool) {
        isEnabled = enabled
        if enabled {
            // 重新获取基准音量
            baseSystemVolume = getSystemVolume()
        }
    }
    
    private func getSystemVolume() -> Float {
        var deviceId: AudioDeviceID = 0
        var propertySize = UInt32(MemoryLayout<AudioDeviceID>.size)
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultOutputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        
        let status = AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &propertyAddress,
            0,
            nil,
            &propertySize,
            &deviceId
        )
        
        guard status == noErr else {
            return 0.5
        }
        
        var volume: Float = 0.5
        propertySize = UInt32(MemoryLayout<Float>.size)
        propertyAddress.mSelector = kAudioDevicePropertyVolumeScalar
        propertyAddress.mScope = kAudioDevicePropertyScopeOutput
        propertyAddress.mElement = kAudioObjectPropertyElementMain
        
        let volumeStatus = AudioObjectGetPropertyData(
            deviceId,
            &propertyAddress,
            0,
            nil,
            &propertySize,
            &volume
        )
        
        return volumeStatus == noErr ? volume : 0.5
    }
    
    private func checkVolumeChange() {
        guard isMonitoring else { return }
        guard isEnabled else { return }
        
        let currentSystemVolume = getSystemVolume()
        
        let volumeDiff = abs(currentSystemVolume - baseSystemVolume)
        guard volumeDiff > 0.01 else {
            return
        }
        
        guard baseSystemVolume > 0 else {
            baseSystemVolume = currentSystemVolume
            return
        }
        
        let volumeRatio = baseSystemVolume / currentSystemVolume
        let newKeyVolume = min(1.0, max(0.0, baseKeyVolume * volumeRatio))
        let newMouseVolume = min(1.0, max(0.0, baseMouseVolume * volumeRatio))
        
        DispatchQueue.main.async { [weak self] in
            self?.volumeChangeCallback?(newKeyVolume, newMouseVolume)
            NotificationCenter.default.post(
                name: VolumeManager.volumeChangedNotification,
                object: nil,
                userInfo: [
                    "keyVolume": newKeyVolume,
                    "mouseVolume": newMouseVolume
                ]
            )
        }
        
        baseSystemVolume = currentSystemVolume
        baseKeyVolume = newKeyVolume
        baseMouseVolume = newMouseVolume
    }
}