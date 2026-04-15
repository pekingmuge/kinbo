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
    
    // 存储每个按键的 attack 层信息，用于实现 attack 与 release 一一对应
    private var keyAttackInfo: [CGKeyCode: (sample: AVAudioPCMBuffer, volume: Float, pitch: Float, delay: TimeInterval)] = [:]
    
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
        
        if isKeyDown {
            // keyDown 事件：播放 attack、body 和 resonance 层
            for layer in layers where layer.type == .attack || layer.type == .body || layer.type == .resonance {
                if let sample = layer.getRandomSample() {
                    let randomVolume = layer.getRandomVolume() * volume
                    let randomPitch = layer.getRandomPitch()
                    let randomDelay = layer.getRandomDelay()
                    
                    // 存储 attack 层信息（仅存储 attack 层的信息用于 release 层）
                    if layer.type == .attack {
                        keyAttackInfo[keyCode] = (sample, randomVolume, randomPitch, randomDelay)
                    }
                    
                    // 播放层
                    playerPool.play(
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
                if let sample = layer.getRandomSample() {
                    // 获取对应的 attack 层信息，如果没有则使用默认值
                    let attackInfo = keyAttackInfo[keyCode]
                    let volume = attackInfo?.volume ?? (layer.getRandomVolume() * self.volume)
                    let pitch = attackInfo?.pitch ?? layer.getRandomPitch()
                    let delay = attackInfo?.delay ?? layer.getRandomDelay()
                    
                    // 播放 release 层
                    playerPool.play(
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
    
    func getIsEnabled() -> Bool {
        return isEnabled
    }
    
    func getVolume() -> Float {
        return volume
    }
}
