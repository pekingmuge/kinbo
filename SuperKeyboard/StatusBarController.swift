//
//  StatusBarController.swift
//  SuperKeyboard
//
//  Created by muge on 2026/4/15.
//

import Cocoa

class StatusBarController: NSObject {
    
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let soundEngine: SoundEngine
    private let eventTapManager: EventTapManager
    
    init(soundEngine: SoundEngine, eventTapManager: EventTapManager) {
        self.soundEngine = soundEngine
        self.eventTapManager = eventTapManager
        
        super.init()
        
        setupStatusBar()
        setupMenu()
    }
    
    private func setupStatusBar() {
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "keyboard", accessibilityDescription: "SuperKeyboard")
        }
    }

    private func setupMenu() {
        let menu = NSMenu()
        
        // 音效风格子菜单
        let profileMenu = NSMenu(title: "音效风格")
        let profileItems = [
            (title: "Keychron", type: SoundProfileType.keychron),
            (title: "Typewriter", type: SoundProfileType.typewriter),
            (title: "Alpaca", type: SoundProfileType.alpaca),
            (title: "Apex Pro TKL v2", type: SoundProfileType.apexProTKLv2),
            (title: "Banana Split", type: SoundProfileType.bananaSplit),
            (title: "G502x Wireless", type: SoundProfileType.g502xWireless),
            (title: "Gateron Black Ink", type: SoundProfileType.gateronBlackInk),
            (title: "Gateron Red Ink", type: SoundProfileType.gateronRedInk),
            (title: "Holy Panda", type: SoundProfileType.holyPanda),
            (title: "iOS", type: SoundProfileType.ios),
            (title: "Logitech G915 TKL Brown", type: SoundProfileType.logitechG915TKLBrown),
            (title: "MX Black", type: SoundProfileType.mxBlack),
            (title: "MX Blue", type: SoundProfileType.mxBlue),
            (title: "MX Brown", type: SoundProfileType.mxBrown),
            (title: "MX Speed Silver", type: SoundProfileType.mxSpeedSilver),
            (title: "NK Cream", type: SoundProfileType.nkCream),
            (title: "Opera GX", type: SoundProfileType.operaGX),
            (title: "Telios V2", type: SoundProfileType.teliosV2)
        ]
        
        let currentProfile = soundEngine.getCurrentProfileType()
        for item in profileItems {
            let menuItem = NSMenuItem(title: item.title, action: #selector(changeProfile(_:)), keyEquivalent: "")
            menuItem.target = self
            menuItem.state = item.type == currentProfile ? .on : .off
            menuItem.representedObject = item.type
            profileMenu.addItem(menuItem)
        }
        
        menu.addItem(withTitle: "音效风格", action: nil, keyEquivalent: "")
        menu.addItem(NSMenuItem.separator())
        menu.addItem(withTitle: "选择风格", action: nil, keyEquivalent: "").submenu = profileMenu
        menu.addItem(NSMenuItem.separator())
        
        // 声音开关
        let soundEnabledItem = NSMenuItem(title: "启用声音", action: #selector(toggleSound(_:)), keyEquivalent: "")
        soundEnabledItem.target = self
        soundEnabledItem.state = soundEngine.getIsEnabled() ? .on : .off
        menu.addItem(soundEnabledItem)
        menu.addItem(NSMenuItem.separator())
        
        // 退出按钮
        let quitItem = NSMenuItem(title: "退出应用", action: #selector(quitApp), keyEquivalent: "")
        quitItem.target = self
        menu.addItem(quitItem)
        
        statusItem.menu = menu
    }
    
    @objc private func changeProfile(_ sender: NSMenuItem) {
        if let profileType = sender.representedObject as? SoundProfileType {
            soundEngine.setProfile(profileType)
            // 更新菜单状态
            if let submenu = sender.menu {
                for item in submenu.items {
                    if let itemType = item.representedObject as? SoundProfileType {
                        item.state = itemType == profileType ? .on : .off
                    }
                }
            }
        }
    }
    
    @objc private func toggleSound(_ sender: NSMenuItem) {
        let newState = !soundEngine.getIsEnabled()
        soundEngine.setEnabled(newState)
        sender.state = newState ? .on : .off
    }
    
    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }
}
