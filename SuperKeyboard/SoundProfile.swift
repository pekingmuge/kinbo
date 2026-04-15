//
//  SoundProfile.swift
//  SuperKeyboard
//
//  Created by muge on 2026/4/15.
//

import Foundation
import Carbon

// 特殊按键的 keycode 枚举
enum SpecialKeyCode {
    static let tab = CGKeyCode(48)         // Tab 键
    static let backspace = CGKeyCode(51)    // Backspace 键
    static let enter = CGKeyCode(36)        // Enter 键
    static let control = CGKeyCode(59)      // Control 键
    static let command = CGKeyCode(55)      // Command 键
    static let option = CGKeyCode(58)       // Option 键
    static let shift = CGKeyCode(56)        // Shift 键
    static let space = CGKeyCode(49)        // Space 键
}

enum SoundProfileType {
    case keychron
    case typewriter
    case alpaca
    case apexProTKLv2
    case bananaSplit
    case g502xWireless
    case gateronBlackInk
    case gateronRedInk
    case holyPanda
    case ios
    case logitechG915TKLBrown
    case mxBlack
    case mxBlue
    case mxBrown
    case mxSpeedSilver
    case nkCream
    case operaGX
    case teliosV2
}

class SoundProfile {
    
    let type: SoundProfileType
    let layers: [SoundLayer]
    let specialSounds: [CGKeyCode: [SoundLayer]] // 特殊按键的声音
    
    init(type: SoundProfileType) {
        self.type = type
        
        switch type {
        case .keychron:
            // Keychron 风格：使用 mx-brown 作为替代
            self.layers = [
//                SoundLayer(type: .attack, sampleFiles: ["profiles/mx-brown/press_key1.mp3", "profiles/mx-brown/press_key2.mp3"]),
                SoundLayer(type: .attack, sampleFiles: ["profiles/back-down.wav", "profiles/back-down.wav"]),
//                SoundLayer(type: .release, sampleFiles: ["profiles/mx-brown/release_key.mp3"])
                SoundLayer(type: .release, sampleFiles: ["profiles/back-up.wav"])
            ]
            self.specialSounds = [:]
            
        case .typewriter:
            // Typewriter 风格：使用 typewriter 目录
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/typewriter/key.wav", "profiles/typewriter/key2.wav"]),
//                SoundLayer(type: .release, sampleFiles: ["profiles/typewriter/key.wav"])
            ]
            
            // 特殊按键的声音
            let enterLayers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/typewriter/enter.wav"])
            ]
            let tabLayers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/typewriter/key.wav"])
            ]
            let backspaceLayers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/typewriter/key.wav"])
            ]
            let controlLayers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/typewriter/key.wav"])
            ]
            let commandLayers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/typewriter/key.wav"])
            ]
            let optionLayers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/typewriter/key.wav"])
            ]
            let shiftLayers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/typewriter/key.wav"])
            ]
            
            self.specialSounds = [
                SpecialKeyCode.enter: enterLayers,
                SpecialKeyCode.tab: tabLayers,
                SpecialKeyCode.backspace: backspaceLayers,
                SpecialKeyCode.control: controlLayers,
                SpecialKeyCode.command: commandLayers,
                SpecialKeyCode.option: optionLayers,
                SpecialKeyCode.shift: shiftLayers
            ]
            
        case .alpaca:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/alpaca/press_key1.mp3", "profiles/alpaca/press_key2.mp3", "profiles/alpaca/press_key3.mp3", "profiles/alpaca/press_key4.mp3", "profiles/alpaca/press_key5.mp3"]),
                SoundLayer(type: .release, sampleFiles: ["profiles/alpaca/release_key.mp3"])
            ]

            self.specialSounds = [
                SpecialKeyCode.space: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/alpaca/press_space.mp3"]),
                    SoundLayer(type: .release, sampleFiles: ["profiles/alpaca/release_space.mp3"])
                ],
                SpecialKeyCode.enter: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/alpaca/press_enter.mp3"]),
                    SoundLayer(type: .release, sampleFiles: ["profiles/alpaca/release_enter.mp3"])
                ],
                SpecialKeyCode.backspace: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/alpaca/press_back.mp3"]),
                    SoundLayer(type: .release, sampleFiles: ["profiles/alpaca/release_back.mp3"])
                ]
            ]
            
        case .apexProTKLv2:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/apex-pro-tkl-v2/key1.wav", "profiles/apex-pro-tkl-v2/key3.wav"]),
                SoundLayer(type: .release, sampleFiles: ["profiles/apex-pro-tkl-v2/key1.wav"])
            ]
            self.specialSounds = [:]
            
        case .bananaSplit:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/banana-split/banana-l-1.wav", "profiles/banana-split/banana-l-2.wav"]),
                SoundLayer(type: .release, sampleFiles: ["profiles/banana-split/banana-l-6.wav", "profiles/banana-split/banana-l-7.wav"])
            ]
            self.specialSounds = [:]
            
        case .g502xWireless:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/g502x-wireless/primary_down.wav"]),
                SoundLayer(type: .release, sampleFiles: ["profiles/g502x-wireless/primary_up.wav"])
            ]
            self.specialSounds = [:]
            
        case .gateronBlackInk:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/gateron-black-ink/press_key1.mp3", "profiles/gateron-black-ink/press_key2.mp3"]),
                SoundLayer(type: .release, sampleFiles: ["profiles/gateron-black-ink/release_key.mp3"])
            ]
            self.specialSounds = [:]
            
        case .gateronRedInk:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/gateron-red-ink/press_key1.mp3", "profiles/gateron-red-ink/press_key2.mp3"]),
                SoundLayer(type: .release, sampleFiles: ["profiles/gateron-red-ink/release_key.mp3"])
            ]
            self.specialSounds = [:]
            
        case .holyPanda:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/holy-panda/press_key1.mp3", "profiles/holy-panda/press_key2.mp3"]),
                SoundLayer(type: .release, sampleFiles: ["profiles/holy-panda/release_key.mp3"])
            ]
            self.specialSounds = [:]
            
        case .ios:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/ios/key.mp3"]),
                SoundLayer(type: .release, sampleFiles: ["profiles/ios/key.mp3"])
            ]
            self.specialSounds = [:]
            
        case .logitechG915TKLBrown:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/logitech-g915-tkl-brown/key-press-1.wav", "profiles/logitech-g915-tkl-brown/key-press-2.wav"]),
                SoundLayer(type: .release, sampleFiles: ["profiles/logitech-g915-tkl-brown/key-release-1.wav", "profiles/logitech-g915-tkl-brown/key-release-2.wav"])
            ]
            self.specialSounds = [:]
            
        case .mxBlack:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/mx-black/press_key1.mp3", "profiles/mx-black/press_key2.mp3"]),
                SoundLayer(type: .release, sampleFiles: ["profiles/mx-black/release_key.mp3"])
            ]
            self.specialSounds = [:]
            
        case .mxBlue:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/mx-blue/press_key1.mp3", "profiles/mx-blue/press_key2.mp3"]),
                SoundLayer(type: .release, sampleFiles: ["profiles/mx-blue/release.mp3"])
            ]
            self.specialSounds = [:]
            
        case .mxBrown:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/mx-brown/press_key1.mp3", "profiles/mx-brown/press_key2.mp3"]),
                SoundLayer(type: .release, sampleFiles: ["profiles/mx-brown/release_key.mp3"])
            ]
            self.specialSounds = [:]
            
        case .mxSpeedSilver:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/mx-speed-silver/mx-speed-silver-1.wav", "profiles/mx-speed-silver/mx-speed-silver-2.wav"]),
                SoundLayer(type: .release, sampleFiles: ["profiles/mx-speed-silver/mx-speed-silver-5.wav", "profiles/mx-speed-silver/mx-speed-silver-6.wav"])
            ]
            self.specialSounds = [:]
            
        case .nkCream:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/nk-cream/a.wav", "profiles/nk-cream/b.wav"]),
                SoundLayer(type: .release, sampleFiles: ["profiles/nk-cream/f.wav"])
            ]
            self.specialSounds = [:]
            
        case .operaGX:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/opera-gx/1real.wav", "profiles/opera-gx/2real.wav", "profiles/opera-gx/3real.wav"]),
                SoundLayer(type: .release, sampleFiles: ["profiles/opera-gx/7real.wav", "profiles/opera-gx/8real.wav"])
            ]
            self.specialSounds = [:]
            
        case .teliosV2:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/telios-v2/key1.wav", "profiles/telios-v2/key2.wav"]),
                SoundLayer(type: .release, sampleFiles: ["profiles/telios-v2/key6.wav"])
            ]
            self.specialSounds = [:]
        }
    }
    
    func getLayers(for keyCode: CGKeyCode) -> [SoundLayer] {
        if let specialLayers = specialSounds[keyCode] {
            return specialLayers
        }
        return layers
    }
    
    static func createProfile(type: SoundProfileType) -> SoundProfile {
        return SoundProfile(type: type)
    }
}
