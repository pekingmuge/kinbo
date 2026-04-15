//
//  SettingsView.swift
//  SuperKeyboard
//
//  Created by muge on 2026/4/15.
//

import SwiftUI

struct SettingsView: View {
    
    let soundEngine: SoundEngine
    let eventTapManager: EventTapManager
    @State private var selectedProfile: SoundProfileType
    @State private var isSoundEnabled: Bool
    
    init(soundEngine: SoundEngine, eventTapManager: EventTapManager) {
        self.soundEngine = soundEngine
        self.eventTapManager = eventTapManager
        self._selectedProfile = State(initialValue: soundEngine.getCurrentProfileType())
        self._isSoundEnabled = State(initialValue: soundEngine.getIsEnabled())
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // 音效风格选择
            VStack(alignment: .leading) {
                Text("音效风格")
                    .font(.headline)
                Picker("风格", selection: $selectedProfile) {
                    Text("Keychron").tag(SoundProfileType.keychron)
                    Text("Typewriter").tag(SoundProfileType.typewriter)
                    Text("Alpaca").tag(SoundProfileType.alpaca)
                    Text("Apex Pro TKL v2").tag(SoundProfileType.apexProTKLv2)
                    Text("Banana Split").tag(SoundProfileType.bananaSplit)
                    Text("G502x Wireless").tag(SoundProfileType.g502xWireless)
                    Text("Gateron Black Ink").tag(SoundProfileType.gateronBlackInk)
                    Text("Gateron Red Ink").tag(SoundProfileType.gateronRedInk)
                    Text("Holy Panda").tag(SoundProfileType.holyPanda)
                    Text("iOS").tag(SoundProfileType.ios)
                    Text("Logitech G915 TKL Brown").tag(SoundProfileType.logitechG915TKLBrown)
                    Text("MX Black").tag(SoundProfileType.mxBlack)
                    Text("MX Blue").tag(SoundProfileType.mxBlue)
                    Text("MX Brown").tag(SoundProfileType.mxBrown)
                    Text("MX Speed Silver").tag(SoundProfileType.mxSpeedSilver)
                    Text("NK Cream").tag(SoundProfileType.nkCream)
                    Text("Opera GX").tag(SoundProfileType.operaGX)
                    Text("Telios V2").tag(SoundProfileType.teliosV2)
                }
                .pickerStyle(MenuPickerStyle())
                .onChange(of: selectedProfile) { _, newValue in
                    soundEngine.setProfile(newValue)
                }
            }
            
            // 声音开关
            Toggle("启用声音", isOn: $isSoundEnabled)
                .onChange(of: isSoundEnabled) { _, newValue in
                    soundEngine.setEnabled(newValue)
                }
            
            // 退出按钮
            Button("退出应用") {
                NSApplication.shared.terminate(nil)
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .padding()
        }
        .padding(20)
    }
}
