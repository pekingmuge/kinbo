//
//  StatusBarController.swift
//  SuperKeyboard
//
//  Created by muge on 2026/4/15.
//

import Cocoa

class StatusBarController: NSObject, NSMenuDelegate {
    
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
        
        // 设置菜单代理
        profileMenu.delegate = self
        
        let profileMenuItem = NSMenuItem(title: NSLocalizedString("menu_sound_profiles", comment: "Sound profiles menu"), action: nil, keyEquivalent: "")
        profileMenuItem.image = NSImage(systemSymbolName: "keyboard", accessibilityDescription: nil)
        profileMenuItem.submenu = profileMenu
        menu.addItem(profileMenuItem)
        menu.addItem(NSMenuItem.separator())
        
        // 音量调节滑块
        let volumeMenuItem = NSMenuItem()
        volumeMenuItem.title = NSLocalizedString("menu_volume", comment: "Volume menu")
        volumeMenuItem.image = NSImage(systemSymbolName: "volume.3", accessibilityDescription: nil)
        menu.addItem(volumeMenuItem)
        
        // 创建音量滑块
        let volumeSlider = NSSlider()
        volumeSlider.sliderType = .linear
        volumeSlider.minValue = 0.0
        volumeSlider.maxValue = 1.0
        volumeSlider.doubleValue = Double(soundEngine.getVolume())
        volumeSlider.target = self
        volumeSlider.action = #selector(volumeSliderChanged(_:))
        volumeSlider.controlSize = .small
        
        // 监听鼠标释放事件
        volumeSlider.target = self
        volumeSlider.action = #selector(volumeSliderChanged(_:))
        volumeSlider.sendAction(on: [.leftMouseUp])
        
        // 创建容器视图来调整边距
        let containerView = NSView(frame: NSRect(x: 0, y: 0, width: 200, height: 24))
        volumeSlider.frame = NSRect(x: 10, y: 2, width: 180, height: 20)
        containerView.addSubview(volumeSlider)
        
        // 创建包含滑块的自定义菜单项
        let sliderMenuItem = NSMenuItem()
        sliderMenuItem.view = containerView
        menu.addItem(sliderMenuItem)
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
    
    @objc private func volumeSliderChanged(_ sender: NSSlider) {
        let volumeValue = Float(sender.doubleValue)
        soundEngine.setVolume(volumeValue)
        // 播放键盘音以预览当前音量
        soundEngine.playSound(for: 0, isKeyDown: true)
    }
    
    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }
    
    private var previewTimer: Timer?
    private var currentPreviewProfile: SoundProfileType?
    private var lastPreviewTime: TimeInterval = 0
    
    // 处理菜单项高亮事件
    func menu(_ menu: NSMenu, willHighlight item: NSMenuItem?) {
        // 停止之前的预览
        stopPreview()
        
        if let item = item, let profileType = item.representedObject as? SoundProfileType {
            currentPreviewProfile = profileType
            // 开始连续预览
            startPreview()
        }
    }
    
    // 开始连续预览
    private func startPreview() {
        guard let profileType = currentPreviewProfile else { return }
        
        // 立即播放一次
        playPreviewSound(for: profileType)
        lastPreviewTime = Date.timeIntervalSinceReferenceDate
        
        // 使用 RunLoop 模式确保定时器在菜单打开时也能工作
        previewTimer = Timer.scheduledTimer(timeInterval: 0.5, target: self, selector: #selector(previewTimerFired), userInfo: profileType, repeats: false)
        RunLoop.current.add(previewTimer!, forMode: .common)
    }
    
    // 定时器触发方法
    @objc private func previewTimerFired(_ timer: Timer) {
        if let profileType = timer.userInfo as? SoundProfileType {
            playPreviewSound(for: profileType)
            
            // 停止当前定时器
            timer.invalidate()
            
            // 使用随机间隔创建新的定时器
            if currentPreviewProfile == profileType {
                // 生成0.2-0.5秒之间的随机延迟
                let randomDelay = 0.1 + Double.random(in: 0...0.3)
                previewTimer = Timer.scheduledTimer(timeInterval: randomDelay, target: self, selector: #selector(previewTimerFired), userInfo: profileType, repeats: false)
                RunLoop.current.add(previewTimer!, forMode: .common)
            }
        }
    }
    
    // 停止预览
    private func stopPreview() {
        previewTimer?.invalidate()
        previewTimer = nil
        currentPreviewProfile = nil
    }
    
    // 播放预览声音
    private func playPreviewSound(for profileType: SoundProfileType) {
        // 临时保存当前配置
        let currentProfile = soundEngine.getCurrentProfileType()
        // 切换到预览的配置
        soundEngine.setProfile(profileType)
        // 随机选择一个 keyCode 来模拟整个键盘
        let randomKeyCode = UInt16(Int.random(in: 0...127))
        // 播放按键声音
        soundEngine.playSound(for: randomKeyCode, isKeyDown: true)
        // 恢复原来的配置
        soundEngine.setProfile(currentProfile)
    }
}
