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
            button.image = NSImage(systemSymbolName: "keyboard", accessibilityDescription: NSLocalizedString("accessibility_keyboard", comment: "SuperKeyboard"))
        }
    }

    private func setupMenu() {
        let menu = NSMenu()
        
        // 音效风格子菜单
        let profileMenu = NSMenu(title: NSLocalizedString("menu_sound_profiles", comment: "Keyboards"))
        let profileItems = [
            (title: NSLocalizedString("profile_alpaca", comment: "Alpaca profile"), type: SoundProfileType.alpaca),
            (title: NSLocalizedString("profile_apex_pro_tkl_v2", comment: "Apex Pro TKL v2 profile"), type: SoundProfileType.apexProTKLv2),
            (title: NSLocalizedString("profile_banana_split", comment: "Banana Split profile"), type: SoundProfileType.bananaSplit),
            (title: NSLocalizedString("profile_g502x_wireless", comment: "G502x Wireless profile"), type: SoundProfileType.g502xWireless),
            (title: NSLocalizedString("profile_gateron_black_ink", comment: "Gateron Black Ink profile"), type: SoundProfileType.gateronBlackInk),
            (title: NSLocalizedString("profile_gateron_red_ink", comment: "Gateron Red Ink profile"), type: SoundProfileType.gateronRedInk),
            (title: NSLocalizedString("profile_holy_panda", comment: "Holy Panda profile"), type: SoundProfileType.holyPanda),
            (title: NSLocalizedString("profile_ios", comment: "iOS profile"), type: SoundProfileType.ios),
            (title: NSLocalizedString("profile_logitech_g915_tkl_brown", comment: "Logitech G915 TKL Brown profile"), type: SoundProfileType.logitechG915TKLBrown),
            (title: NSLocalizedString("profile_mx_black", comment: "MX Black profile"), type: SoundProfileType.mxBlack),
            (title: NSLocalizedString("profile_mx_blue", comment: "MX Blue profile"), type: SoundProfileType.mxBlue),
            (title: NSLocalizedString("profile_mx_brown", comment: "MX Brown profile"), type: SoundProfileType.mxBrown),
            (title: NSLocalizedString("profile_mx_speed_silver", comment: "MX Speed Silver profile"), type: SoundProfileType.mxSpeedSilver),
            (title: NSLocalizedString("profile_nk_cream", comment: "NK Cream profile"), type: SoundProfileType.nkCream),
            (title: NSLocalizedString("profile_keychron", comment: "Keychron profile"), type: SoundProfileType.keychron),
            (title: NSLocalizedString("profile_opera_gx", comment: "Opera GX profile"), type: SoundProfileType.operaGX),
            (title: NSLocalizedString("profile_telios_v2", comment: "Telios V2 profile"), type: SoundProfileType.teliosV2),
            (title: NSLocalizedString("profile_typewriter", comment: "Typewriter profile"), type: SoundProfileType.typewriter),
        ]
        
        let currentProfile = soundEngine.getCurrentProfileType()
        for item in profileItems {
            let menuItem = NSMenuItem(title: item.title, action: #selector(changeProfile(_:)), keyEquivalent: "")
            menuItem.target = self
            menuItem.state = item.type == currentProfile ? .on : .off
            menuItem.representedObject = item.type
            profileMenu.addItem(menuItem)
        }
        
        let profileMenuItem = NSMenuItem(title: NSLocalizedString("menu_sound_profiles", comment: "Sound profiles menu"), action: nil, keyEquivalent: "")
        profileMenuItem.image = NSImage(systemSymbolName: "keyboard", accessibilityDescription: nil)
        profileMenuItem.submenu = profileMenu
        menu.addItem(profileMenuItem)
        menu.addItem(NSMenuItem.separator())
        
        // 音量调节子菜单
        let volumeMenu = NSMenu(title: NSLocalizedString("menu_volume", comment: "Volume menu"))
        let volumeLevels = [
            (title: NSLocalizedString("volume_mute", comment: "Mute"), value: 0.0),
            (title: NSLocalizedString("volume_25", comment: "25% volume"), value: 0.25),
            (title: NSLocalizedString("volume_50", comment: "50% volume"), value: 0.5),
            (title: NSLocalizedString("volume_75", comment: "75% volume"), value: 0.75),
            (title: NSLocalizedString("volume_100", comment: "100% volume"), value: 1.0)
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
        
        let volumeMenuItem = NSMenuItem(title: NSLocalizedString("menu_volume", comment: "Volume menu"), action: nil, keyEquivalent: "")
        volumeMenuItem.image = NSImage(systemSymbolName: "volume.3", accessibilityDescription: nil)
        volumeMenuItem.submenu = volumeMenu
        menu.addItem(volumeMenuItem)
        menu.addItem(NSMenuItem.separator())
        
        // 退出按钮
        let quitItem = NSMenuItem(title: NSLocalizedString("menu_quit", comment: "Quit menu item"), action: #selector(quitApp), keyEquivalent: "")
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
