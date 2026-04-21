//
//  SoundProfile.swift
//  Kinbo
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

enum SoundProfileType: String, CaseIterable {
    case alpaca
    case keychron
    case typewriter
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
                SoundLayer(type: .attack, sampleFiles: [
                    "profiles/kmax-red/alpha_down_01.wav",
                    "profiles/kmax-red/alpha_down_02.wav",
                    "profiles/kmax-red/alpha_down_03.wav"
                ]),
                SoundLayer(type: .release, sampleFiles: [
                    "profiles/kmax-red/alpha_up_01.wav"
                ])
            ]
            self.specialSounds = [
                SpecialKeyCode.space: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/kmax-red/space_down_01.wav"]),
                    SoundLayer(type: .release, sampleFiles: ["profiles/kmax-red/space_up_01.wav"])
                ],
                SpecialKeyCode.backspace: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/kmax-red/backspace_down_01.wav"]),
                    SoundLayer(type: .release, sampleFiles: ["profiles/kmax-red/backspace_up_01.wav"])
                ],
                SpecialKeyCode.enter: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/kmax-red/enter_down_01.wav"]),
                    SoundLayer(type: .release, sampleFiles: ["profiles/kmax-red/enter_up_01.wav"])
                ]
            ]
            
        case .typewriter:
            // Typewriter 风格：使用 typewriter 目录
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: [
                    "profiles/typewriter/key.wav",
                    "profiles/typewriter/key2.wav"
                ])
            ]
            
            // 特殊按键的声音
            let enterLayers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/typewriter/enter.wav"])
            ]
            
            self.specialSounds = [
                SpecialKeyCode.enter: enterLayers,
            ]
            
        case .alpaca:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: [
                    "profiles/alpaca/press_key1.mp3",
                    "profiles/alpaca/press_key2.mp3",
                    "profiles/alpaca/press_key3.mp3",
                    "profiles/alpaca/press_key4.mp3",
                    "profiles/alpaca/press_key5.mp3"
                ]),
                SoundLayer(type: .release, sampleFiles: [
                    "profiles/alpaca/release_key.mp3"
                ])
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
                SoundLayer(type: .attack, sampleFiles: [
                    "profiles/apex-pro-tkl-v2/key1_press.wav",
                    "profiles/apex-pro-tkl-v2/key3_press.wav",
                    "profiles/apex-pro-tkl-v2/key4_press.wav"
                ]),
                SoundLayer(type: .release, sampleFiles: [
                    "profiles/apex-pro-tkl-v2/key1_release.wav",
                    "profiles/apex-pro-tkl-v2/key3_release.wav",
                    "profiles/apex-pro-tkl-v2/key4_release.wav"
                ])
            ]
            self.specialSounds = [
                SpecialKeyCode.space: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/apex-pro-tkl-v2/space_press.wav"]),
                    SoundLayer(type: .release, sampleFiles: ["profiles/apex-pro-tkl-v2/space_release.wav"])
                ],
                SpecialKeyCode.enter: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/apex-pro-tkl-v2/enter_press.wav"]),
                    SoundLayer(type: .release, sampleFiles: ["profiles/apex-pro-tkl-v2/enter_release.wav"])
                ]
            ]
            
        case .bananaSplit:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: [
                    "profiles/banana-split/banana-l-1_press.wav",
                    "profiles/banana-split/banana-l-2_press.wav",
                    "profiles/banana-split/banana-l-3_press.wav",
                    "profiles/banana-split/banana-l-4_press.wav",
                    "profiles/banana-split/banana-l-5_press.wav",
                    "profiles/banana-split/banana-l-6_press.wav",
                    "profiles/banana-split/banana-l-7_press.wav"
                ]),
                SoundLayer(type: .release, sampleFiles: [
                    "profiles/banana-split/banana-l-1_release.wav",
                    "profiles/banana-split/banana-l-2_release.wav",
                    "profiles/banana-split/banana-l-3_release.wav",
                    "profiles/banana-split/banana-l-4_release.wav",
                    "profiles/banana-split/banana-l-5_release.wav",
                    "profiles/banana-split/banana-l-6_release.wav",
                    "profiles/banana-split/banana-l-7_release.wav"
                ])
            ]
            self.specialSounds = [:]
            
        case .g502xWireless:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: [
                    "profiles/g502x-wireless/primary_down.wav",
                    "profiles/g502x-wireless/secondary_down.wav"
                ]),
                SoundLayer(type: .release, sampleFiles: [
                    "profiles/g502x-wireless/primary_up.wav",
                    "profiles/g502x-wireless/secondary_up.wav"
                ])
            ]
            self.specialSounds = [:]
            
        case .gateronBlackInk:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: [
                    "profiles/gateron-black-ink/press_key1.mp3",
                    "profiles/gateron-black-ink/press_key2.mp3",
                    "profiles/gateron-black-ink/press_key3.mp3",
                    "profiles/gateron-black-ink/press_key4.mp3",
                    "profiles/gateron-black-ink/press_key5.mp3"
                ]),
                SoundLayer(type: .release, sampleFiles: [
                    "profiles/gateron-black-ink/release_key.mp3"
                ])
            ]
            self.specialSounds = [
                SpecialKeyCode.space: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/gateron-black-ink/press_space.mp3"]),
                    SoundLayer(type: .release, sampleFiles: ["profiles/gateron-black-ink/release_space.mp3"])
                ],
                SpecialKeyCode.backspace: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/gateron-black-ink/press_back.mp3"]),
                    SoundLayer(type: .release, sampleFiles: ["profiles/gateron-black-ink/release_back.mp3"])
                ],
                SpecialKeyCode.enter: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/gateron-black-ink/press_enter.mp3"]),
                    SoundLayer(type: .release, sampleFiles: ["profiles/gateron-black-ink/release_enter.mp3"])
                ]
            ]
            
        case .gateronRedInk:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: [
                    "profiles/gateron-red-ink/press_key1.mp3",
                    "profiles/gateron-red-ink/press_key2.mp3",
                    "profiles/gateron-red-ink/press_key3.mp3",
                    "profiles/gateron-red-ink/press_key4.mp3",
                    "profiles/gateron-red-ink/press_key5.mp3"
                ]),
                SoundLayer(type: .release, sampleFiles: [
                    "profiles/gateron-red-ink/release_key.mp3"
                ])
            ]
            self.specialSounds = [
                SpecialKeyCode.space: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/gateron-red-ink/press_space.mp3"]),
                    SoundLayer(type: .release, sampleFiles: ["profiles/gateron-red-ink/release_space.mp3"])
                ],
                SpecialKeyCode.backspace: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/gateron-red-ink/press_back.mp3"]),
                    SoundLayer(type: .release, sampleFiles: ["profiles/gateron-red-ink/release_back.mp3"])
                ],
                SpecialKeyCode.enter: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/gateron-red-ink/press_enter.mp3"]),
                    SoundLayer(type: .release, sampleFiles: ["profiles/gateron-red-ink/release_enter.mp3"])
                ]
            ]
            
        case .holyPanda:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: [
                    "profiles/holy-panda/press_key1.mp3",
                    "profiles/holy-panda/press_key2.mp3",
                    "profiles/holy-panda/press_key3.mp3",
                    "profiles/holy-panda/press_key4.mp3",
                    "profiles/holy-panda/press_key5.mp3"
                ]),
                SoundLayer(type: .release, sampleFiles: [
                    "profiles/holy-panda/release_key.mp3"
                ])
            ]
            self.specialSounds = [
                SpecialKeyCode.space: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/holy-panda/press_space.mp3"]),
                    SoundLayer(type: .release, sampleFiles: ["profiles/holy-panda/release_space.mp3"])
                ],
                SpecialKeyCode.backspace: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/holy-panda/press_back.mp3"]),
                    SoundLayer(type: .release, sampleFiles: ["profiles/holy-panda/release_back.mp3"])
                ],
                SpecialKeyCode.enter: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/holy-panda/press_enter.mp3"]),
                    SoundLayer(type: .release, sampleFiles: ["profiles/holy-panda/release_enter.mp3"])
                ]
            ]
            
        case .ios:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: ["profiles/ios/key.mp3"])
            ]
            self.specialSounds = [
                SpecialKeyCode.space: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/ios/alt.mp3"])
                ],
                SpecialKeyCode.backspace: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/ios/back.mp3"])
                ],
                SpecialKeyCode.enter: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/ios/alt.mp3"])
                ],
                SpecialKeyCode.command: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/ios/alt.mp3"])
                ],
                SpecialKeyCode.option: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/ios/alt.mp3"])
                ],
                SpecialKeyCode.control: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/ios/alt.mp3"])
                ],
                SpecialKeyCode.shift: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/ios/alt.mp3"])
                ],
            ]
            
        case .logitechG915TKLBrown:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: [
                    "profiles/logitech-g915-tkl-brown/key-press-1.wav",
                    "profiles/logitech-g915-tkl-brown/key-press-2.wav",
                    "profiles/logitech-g915-tkl-brown/key-press-3.wav",
                    "profiles/logitech-g915-tkl-brown/key-press-4.wav",
                    "profiles/logitech-g915-tkl-brown/key-press-5.wav"
                ]),
                SoundLayer(type: .release, sampleFiles: [
                    "profiles/logitech-g915-tkl-brown/key-release-1.wav",
                    "profiles/logitech-g915-tkl-brown/key-release-2.wav",
                    "profiles/logitech-g915-tkl-brown/key-release-3.wav",
                    "profiles/logitech-g915-tkl-brown/key-release-4.wav",
                    "profiles/logitech-g915-tkl-brown/key-release-5.wav"
                ])
            ]
            self.specialSounds = [
                SpecialKeyCode.space: [
                    SoundLayer(type: .attack, sampleFiles: [
                        "profiles/logitech-g915-tkl-brown/space-press-1.wav",
                        "profiles/logitech-g915-tkl-brown/space-press-2.wav"
                    ]),
                    SoundLayer(type: .release, sampleFiles: [
                        "profiles/logitech-g915-tkl-brown/space-release-1.wav",
                        "profiles/logitech-g915-tkl-brown/space-release-2.wav"
                    ])
                ],
                SpecialKeyCode.enter: [
                    SoundLayer(type: .attack, sampleFiles: [
                        "profiles/logitech-g915-tkl-brown/enter-press-1.wav",
                        "profiles/logitech-g915-tkl-brown/enter-press-2.wav"
                    ]),
                    SoundLayer(type: .release, sampleFiles: [
                        "profiles/logitech-g915-tkl-brown/enter-release-1.wav",
                        "profiles/logitech-g915-tkl-brown/enter-release-2.wav"
                    ])
                ]
            ]
            
        case .mxBlack:
            self.layers = [
                SoundLayer(type: .attack, sampleFiles: [
                    "profiles/mx-black/press_key1.mp3",
                    "profiles/mx-black/press_key2.mp3",
                    "profiles/mx-black/press_key3.mp3",
                    "profiles/mx-black/press_key4.mp3",
                    "profiles/mx-black/press_key5.mp3"
                ]),
                SoundLayer(type: .release, sampleFiles: [
                    "profiles/mx-black/release_key.mp3"
                ])
            ]
            self.specialSounds = [
                SpecialKeyCode.space: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/mx-black/press_space.mp3"]),
                    SoundLayer(type: .release, sampleFiles: ["profiles/mx-black/release_space.mp3"])
                ],
                SpecialKeyCode.backspace: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/mx-black/press_back.mp3"]),
                    SoundLayer(type: .release, sampleFiles: ["profiles/mx-black/release_back.mp3"])
                ],
                SpecialKeyCode.enter: [
                    SoundLayer(type: .attack, sampleFiles: ["profiles/mx-black/press_enter.mp3"]),
                    SoundLayer(type: .release, sampleFiles: ["profiles/mx-black/release_enter.mp3"])
                ]
            ]
            
        case .mxBlue:
            self.layers = SoundLayer.createLayers(from: [
                (attack: "profiles/mx-blue/press_key1.mp3", release: "profiles/mx-blue/release.mp3"),
                (attack: "profiles/mx-blue/press_key2.mp3", release: "profiles/mx-blue/release.mp3"),
                (attack: "profiles/mx-blue/press_key3.mp3", release: "profiles/mx-blue/release.mp3"),
                (attack: "profiles/mx-blue/press_key4.mp3", release: "profiles/mx-blue/release.mp3"),
                (attack: "profiles/mx-blue/press_key5.mp3", release: "profiles/mx-blue/release.mp3")
            ])
            self.specialSounds = [:]
            
        case .mxBrown:
            self.layers = SoundLayer.createLayers(from: [
                (attack: "profiles/mx-brown/press_key1.mp3", release: "profiles/mx-brown/release_key.mp3"),
                (attack: "profiles/mx-brown/press_key2.mp3", release: "profiles/mx-brown/release_key.mp3"),
                (attack: "profiles/mx-brown/press_key3.mp3", release: "profiles/mx-brown/release_key.mp3"),
                (attack: "profiles/mx-brown/press_key4.mp3", release: "profiles/mx-brown/release_key.mp3"),
                (attack: "profiles/mx-brown/press_key5.mp3", release: "profiles/mx-brown/release_key.mp3")
            ])
            self.specialSounds = [
                SpecialKeyCode.space: SoundLayer.createLayers(from: [
                    (attack: "profiles/mx-brown/press_space.mp3", release: "profiles/mx-brown/release_space.mp3")
                ]),
                SpecialKeyCode.backspace: SoundLayer.createLayers(from: [
                    (attack: "profiles/mx-brown/press_back.mp3", release: "profiles/mx-brown/release_back.mp3")
                ]),
                SpecialKeyCode.enter: SoundLayer.createLayers(from: [
                    (attack: "profiles/mx-brown/press_enter.mp3", release: "profiles/mx-brown/release_enter.mp3")
                ])
            ]
            
        case .mxSpeedSilver:
            self.layers = SoundLayer.createLayers(from: [
                (attack: "profiles/mx-speed-silver/mx-speed-silver-1_press.wav", release: "profiles/mx-speed-silver/mx-speed-silver-1_release.wav"),
                (attack: "profiles/mx-speed-silver/mx-speed-silver-2_press.wav", release: "profiles/mx-speed-silver/mx-speed-silver-2_release.wav"),
                (attack: "profiles/mx-speed-silver/mx-speed-silver-3_press.wav", release: "profiles/mx-speed-silver/mx-speed-silver-3_release.wav"),
                (attack: "profiles/mx-speed-silver/mx-speed-silver-4_press.wav", release: "profiles/mx-speed-silver/mx-speed-silver-4_release.wav"),
                (attack: "profiles/mx-speed-silver/mx-speed-silver-5_press.wav", release: "profiles/mx-speed-silver/mx-speed-silver-5_release.wav"),
                (attack: "profiles/mx-speed-silver/mx-speed-silver-6_press.wav", release: "profiles/mx-speed-silver/mx-speed-silver-6_release.wav"),
            ])
            self.specialSounds = [:]
            
        case .nkCream:
            self.layers = SoundLayer.createLayers(from: [
                (attack: "profiles/nk-cream/a_press.wav", release: "profiles/nk-cream/a_release.wav"),
                (attack: "profiles/nk-cream/b_press.wav", release: "profiles/nk-cream/b_release.wav"),
                (attack: "profiles/nk-cream/c_press.wav", release: "profiles/nk-cream/c_release.wav"),
                (attack: "profiles/nk-cream/d_press.wav", release: "profiles/nk-cream/d_release.wav"),
                (attack: "profiles/nk-cream/e_press.wav", release: "profiles/nk-cream/e_release.wav"),
                (attack: "profiles/nk-cream/f_press.wav", release: "profiles/nk-cream/f_release.wav"),
            ])
            self.specialSounds = [
                SpecialKeyCode.space: SoundLayer.createLayers(from: [
                    (attack: "profiles/nk-cream/space_press.wav", release: "profiles/nk-cream/space_release.wav")
                ]),
                SpecialKeyCode.backspace: SoundLayer.createLayers(from: [
                    (attack: "profiles/nk-cream/backspace_press.wav", release: "profiles/nk-cream/backspace_release.wav")
                ]),
                SpecialKeyCode.enter: SoundLayer.createLayers(from: [
                    (attack: "profiles/nk-cream/enter_press.wav", release: "profiles/nk-cream/enter_release.wav")
                ]),
                SpecialKeyCode.shift: SoundLayer.createLayers(from: [
                    (attack: "profiles/nk-cream/shift_press.wav", release: "profiles/nk-cream/shift_release.wav")
                ]),
                SpecialKeyCode.tab: SoundLayer.createLayers(from: [
                    (attack: "profiles/nk-cream/tab_press.wav", release: "profiles/nk-cream/tab_release.wav")
                ]),
            ]
            
        case .operaGX:
            self.layers = SoundLayer.createLayers(attackFiles: [
                "profiles/opera-gx/1real.wav",
                "profiles/opera-gx/2real.wav",
                "profiles/opera-gx/3real.wav",
                "profiles/opera-gx/4real.wav",
                "profiles/opera-gx/5real.wav",
                "profiles/opera-gx/6real.wav",
                "profiles/opera-gx/7real.wav",
                "profiles/opera-gx/8real.wav",
                "profiles/opera-gx/9real.wav",
                "profiles/opera-gx/10real.wav",
                "profiles/opera-gx/11real.wav",
                "profiles/opera-gx/12real.wav",
            ])
            self.specialSounds = [
                SpecialKeyCode.space: SoundLayer.createLayers(attackFiles: ["profiles/opera-gx/space.wav"]),
                SpecialKeyCode.backspace: SoundLayer.createLayers(attackFiles: ["profiles/opera-gx/backspace.wav"]),
                SpecialKeyCode.enter: SoundLayer.createLayers(attackFiles: ["profiles/opera-gx/enter.wav"])
            ]
            
        case .teliosV2:
            self.layers = SoundLayer.createLayers(from: [
                (attack: "profiles/telios-v2/key1_press.wav", release: "profiles/telios-v2/key1_release.wav"),
                (attack: "profiles/telios-v2/key2_press.wav", release: "profiles/telios-v2/key2_release.wav"),
                (attack: "profiles/telios-v2/key3_press.wav", release: "profiles/telios-v2/key3_release.wav"),
                (attack: "profiles/telios-v2/key4_press.wav", release: "profiles/telios-v2/key4_release.wav"),
                (attack: "profiles/telios-v2/key5_press.wav", release: "profiles/telios-v2/key5_release.wav"),
            ])
            self.specialSounds = [
                SpecialKeyCode.space: SoundLayer.createLayers(from: [
                    (attack: "profiles/telios-v2/space_press.wav", release: "profiles/telios-v2/space_release.wav")
                ]),
                SpecialKeyCode.backspace: SoundLayer.createLayers(from: [
                    (attack: "profiles/telios-v2/back_press.wav", release: "profiles/telios-v2/back_release.wav")
                ]),
                SpecialKeyCode.enter: SoundLayer.createLayers(from: [
                    (attack: "profiles/telios-v2/ent_press.wav", release: "profiles/telios-v2/ent_release.wav")
                ]),
                SpecialKeyCode.shift: SoundLayer.createLayers(from: [
                    (attack: "profiles/telios-v2/shift_press.wav", release: "profiles/telios-v2/shift_release.wav")
                ]),
                SpecialKeyCode.tab: SoundLayer.createLayers(from: [
                    (attack: "profiles/telios-v2/tab_press.wav", release: "profiles/telios-v2/tab_release.wav")
                ]),
                SpecialKeyCode.control: SoundLayer.createLayers(from: [
                    (attack: "profiles/telios-v2/ctrl_press.wav", release: "profiles/telios-v2/ctrl_release.wav")
                ]),
                SpecialKeyCode.option: SoundLayer.createLayers(from: [
                    (attack: "profiles/telios-v2/ctrl_press.wav", release: "profiles/telios-v2/ctrl_release.wav")
                ]),
                SpecialKeyCode.command: SoundLayer.createLayers(from: [
                    (attack: "profiles/telios-v2/ctrl_press.wav", release: "profiles/telios-v2/ctrl_release.wav")
                ]),
            ]
        }
    }
    
    func getLayers(for keyCode: CGKeyCode) -> [SoundLayer] {
        // 统一左右 Shift 键（左 Shift=56，右 Shift=60）
        let lookupKeyCode: CGKeyCode
        if keyCode == 60 {
            lookupKeyCode = 56  // 右 Shift 映射到左 Shift
        } else {
            lookupKeyCode = keyCode
        }
        
        if let specialLayers = specialSounds[lookupKeyCode] {
            return specialLayers
        }
        return layers
    }
    
    static func createProfile(type: SoundProfileType) -> SoundProfile {
        return SoundProfile(type: type)
    }
}
