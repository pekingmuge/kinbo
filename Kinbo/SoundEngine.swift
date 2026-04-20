//
//  SoundEngine.swift
//  Kinbo
//
//  Created by muge on 2026/4/15.
//

import AVFoundation
import Carbon

class SoundEngine {
    
    private let keyPlayerPool = AudioPlayerPool()
    private let mousePlayerPool = AudioPlayerPool()
    private var currentProfile: SoundProfile
    private var keyVolume: Float = 1.0
    private var mouseVolume: Float = 1.0
    private let settingsStorage = SettingsStorage()
    private let volumeManager = VolumeManager.shared
    
    private var mouseDownBuffer: AVAudioPCMBuffer?
    private var mouseUpBuffer: AVAudioPCMBuffer?
    
    // 存储每个按键的 attack 层信息，用于实现 attack 与 release 一一对应
    private var keyAttackInfo: [CGKeyCode: (sample: AVAudioPCMBuffer, volume: Float, pitch: Float, delay: TimeInterval)] = [:]
    
    // 标志，用于指示是否正在调节滑块
    var isAdjustingSlider = false
    
    init() {
        // 加载保存的设置
        let savedProfile = settingsStorage.loadProfile()
        self.currentProfile = SoundProfile(type: savedProfile)
        self.keyVolume = settingsStorage.loadKeyVolume()
        self.mouseVolume = settingsStorage.loadMouseVolume()
        
        // 预加载鼠标声音文件
        loadMouseSounds()
        
        // 开始监听系统音量变化
        volumeManager.startMonitoring(
            initialKeyVolume: keyVolume,
            initialMouseVolume: mouseVolume,
            callback: { [weak self] newKeyVolume, newMouseVolume in
                self?.keyVolume = newKeyVolume
                self?.mouseVolume = newMouseVolume
                self?.settingsStorage.saveKeyVolume(newKeyVolume)
                self?.settingsStorage.saveMouseVolume(newMouseVolume)
            }
        )
        
        // 设置动态音量平衡的开关状态
        let isEnabled = settingsStorage.loadDynamicVolumeBalancing()
        volumeManager.setEnabled(isEnabled)
    }
    
    deinit {
        volumeManager.stopMonitoring()
    }
    
    func setDynamicVolumeBalancing(_ enabled: Bool) {
        volumeManager.setEnabled(enabled)
        settingsStorage.saveDynamicVolumeBalancing(enabled)
    }
    
    func getDynamicVolumeBalancing() -> Bool {
        return settingsStorage.loadDynamicVolumeBalancing()
    }
    
    private func loadMouseSounds() {
        if let mouseDownURL = Bundle.main.url(forResource: "mouse_down_01", withExtension: "wav", subdirectory: "mouse"),
           let mouseDownBuffer = loadAudioBuffer(from: mouseDownURL) {
            self.mouseDownBuffer = mouseDownBuffer
        }
        
        if let mouseUpURL = Bundle.main.url(forResource: "mouse_up_01", withExtension: "wav", subdirectory: "mouse"),
           let mouseUpBuffer = loadAudioBuffer(from: mouseUpURL) {
            self.mouseUpBuffer = mouseUpBuffer
        }
    }
    
    private func loadAudioBuffer(from url: URL) -> AVAudioPCMBuffer? {
        guard let file = try? AVAudioFile(forReading: url) else { return nil }
        guard let format = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: file.fileFormat.sampleRate, channels: file.fileFormat.channelCount, interleaved: false) else { return nil }
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(file.length)) else { return nil }
        
        do {
            try file.read(into: buffer)
            return buffer
        } catch {
            print("Failed to load audio buffer: \(error)")
            return nil
        }
    }
    
    func setProfile(_ type: SoundProfileType) {
        currentProfile = SoundProfile(type: type)
        settingsStorage.saveProfile(type)
    }

    func setVolume(_ volume: Float) {
        self.keyVolume = max(0.0, min(1.0, volume))
        settingsStorage.saveKeyVolume(self.keyVolume)
        volumeManager.updateBaseVolumes(keyVolume: self.keyVolume, mouseVolume: self.mouseVolume)
    }
    
    func getVolume() -> Float {
        return keyVolume
    }
    
    func setMouseSoundVolume(_ volume: Float) {
        self.mouseVolume = max(0.0, min(1.0, volume))
        settingsStorage.saveMouseVolume(self.mouseVolume)
        volumeManager.updateBaseVolumes(keyVolume: self.keyVolume, mouseVolume: self.mouseVolume)
    }
    
    func getMouseSoundVolume() -> Float {
        return mouseVolume
    }
    
    func playKeySound(for keyCode: CGKeyCode, isKeyDown: Bool) {
        guard keyVolume > 0 else { return }
        let layers = currentProfile.getLayers(for: keyCode)
        
        if isKeyDown {
            // keyDown 事件：播放 attack、body 和 resonance 层
            for layer in layers where layer.type == .attack || layer.type == .body || layer.type == .resonance {
                if let sample = layer.getSample(forKeyCode: keyCode) {
                    let randomVolume = layer.getRandomVolume() * keyVolume
                    let randomPitch = layer.getRandomPitch()
                    let randomDelay = layer.getRandomDelay()
                    
                    // 存储 attack 层信息（仅存储 attack 层的信息用于 release 层）
                    if layer.type == .attack {
                        keyAttackInfo[keyCode] = (sample, randomVolume, randomPitch, randomDelay)
                    }
                    
                    // 播放层
                    keyPlayerPool.play(
                        buffer: sample,
                        volume: randomVolume,
                        pitch: randomPitch,
                        delay: randomDelay
                    )
                }
            }
        } else {
            // keyUp 事件：播放 release 层，使用与 attack 层对应的信息
            for layer in layers where layer.type == .release {
                if let sample = layer.getSample(forKeyCode: keyCode) {
                    // 获取对应的 attack 层信息，如果没有则使用默认值
                    let attackInfo = keyAttackInfo[keyCode]
                    let volume = attackInfo?.volume ?? (layer.getRandomVolume() * self.keyVolume)
                    let pitch = attackInfo?.pitch ?? layer.getRandomPitch()
                    let delay = attackInfo?.delay ?? layer.getRandomDelay()
                    
                    // 播放 release 层
                    keyPlayerPool.play(
                        buffer: sample,
                        volume: volume,
                        pitch: pitch,
                        delay: delay
                    )
                    
                    // 清除存储的 attack 层信息
                    keyAttackInfo.removeValue(forKey: keyCode)
                }
            }
        }
    }
    
    func getCurrentProfileType() -> SoundProfileType {
        return currentProfile.type
    }
    

    
    func playMouseSound(isDown: Bool) {
        guard mouseVolume > 0, !isAdjustingSlider else { return }
        let buffer = isDown ? mouseDownBuffer : mouseUpBuffer
        guard let audioBuffer = buffer else { return }

        mousePlayerPool.play(
            buffer: audioBuffer,
            volume: mouseVolume,
            pitch: 1.0,
            delay: 0.0
        )
    }
}
