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
        
        let profileMenuItem = NSMenuItem(title: "Keyboard", action: nil, keyEquivalent: "")
        profileMenuItem.image = NSImage(systemSymbolName: "keyboard", accessibilityDescription: nil)
        profileMenuItem.submenu = profileMenu
        menu.addItem(profileMenuItem)
        menu.addItem(NSMenuItem.separator())
        
        // 音量调节子菜单
        let volumeMenu = NSMenu(title: "Volumn")
        let volumeLevels = [
            (title: "Mute", value: 0.0),
            (title: "25%", value: 0.25),
            (title: "50%", value: 0.5),
            (title: "75%", value: 0.75),
            (title: "100%", value: 1.0)
        ]
        
        let currentVolume = soundEngine.getVolume()
        for level in volumeLevels {
            let menuItem = NSMenuItem(title: level.title, action: #selector(changeVolume(_:)), keyEquivalent: "")
            menuItem.target = self
            menuItem.state = abs(Double(level.value) - Double(currentVolume)) < 0.01 ? .on : .off
            menuItem.representedObject = level.value
            
            // 添加音量图标
            switch level.value {
            case 0.0:
                menuItem.image = NSImage(systemSymbolName: "volume.mute", accessibilityDescription: nil)
            case 0.25:
                menuItem.image = NSImage(systemSymbolName: "volume.low", accessibilityDescription: nil)
            case 0.5:
                menuItem.image = NSImage(systemSymbolName: "volume.medium", accessibilityDescription: nil)
            case 0.75, 1.0:
                menuItem.image = NSImage(systemSymbolName: "volume.high", accessibilityDescription: nil)
            default:
                menuItem.image = NSImage(systemSymbolName: "volume.medium", accessibilityDescription: nil)
            }
            
            volumeMenu.addItem(menuItem)
        }
        
        let volumeMenuItem = NSMenuItem(title: "Volumn", action: nil, keyEquivalent: "")
        volumeMenuItem.image = NSImage(systemSymbolName: "volume.3", accessibilityDescription: nil)
        volumeMenuItem.submenu = volumeMenu
        menu.addItem(volumeMenuItem)
        menu.addItem(NSMenuItem.separator())
        
        // 退出按钮
        let quitItem = NSMenuItem(title: "Quit", action: #selector(quitApp), keyEquivalent: "")
        quitItem.target = self
        quitItem.image = NSImage(systemSymbolName: "power", accessibilityDescription: nil)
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
    
    @objc private func changeVolume(_ sender: NSMenuItem) {
        if let volumeValue = sender.representedObject as? Float {
            soundEngine.setVolume(volumeValue)
            // 更新菜单状态
            if let submenu = sender.menu {
                for item in submenu.items {
                    if let itemValue = item.representedObject as? Float {
                        item.state = abs(Double(itemValue) - Double(volumeValue)) < 0.01 ? .on : .off
                    }
                }
            }
        }
    }
    
    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }
}
