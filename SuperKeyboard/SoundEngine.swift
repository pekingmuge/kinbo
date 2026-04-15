//
//  SoundEngine.swift
//  SuperKeyboard
//
//  Created by muge on 2026/4/15.
//

import AVFoundation
import Carbon

class SoundEngine {
    
    private let playerPool = AudioPlayerPool()
    private var currentProfile: SoundProfile
    private var isEnabled = true
    private var volume: Float = 1.0
    
    init() {
        // 初始化默认使用 Keychron 风格
        self.currentProfile = SoundProfile(type: .keychron)
    }
    
    func setProfile(_ type: SoundProfileType) {
        currentProfile = SoundProfile(type: type)
    }
    
    func setEnabled(_ enabled: Bool) {
        isEnabled = enabled
    }
    
    func setVolume(_ volume: Float) {
        self.volume = max(0.0, min(1.0, volume))
    }
    
    func playSound(for keyCode: CGKeyCode, isKeyDown: Bool) {
        guard isEnabled else {
            return
        }
        
        let layers = currentProfile.getLayers(for: keyCode)
        
        for layer in layers {
            // 根据事件类型决定播放哪些层
            if isKeyDown {
                // keyDown 事件：只播放 attack 层
                if layer.type == .attack {
                    playLayer(layer)
                }
            } else {
                // keyUp 事件：只播放 release 层
                if layer.type == .release {
                    playLayer(layer)
                }
            }
        }
    }
    
    private func playLayer(_ layer: SoundLayer) {
        guard let sample = layer.getRandomSample() else {
            return
        }
        
        let randomVolume = layer.getRandomVolume() * volume
        let randomPitch = layer.getRandomPitch()
        let randomDelay = layer.getRandomDelay()
        
        playerPool.play(
            buffer: sample,
            volume: randomVolume,
            pitch: randomPitch,
            delay: randomDelay
        )
    }
    
    func getCurrentProfileType() -> SoundProfileType {
        return currentProfile.type
    }
    
    func getIsEnabled() -> Bool {
        return isEnabled
    }
    
    func getVolume() -> Float {
        return volume
    }
}
