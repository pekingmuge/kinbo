//
//  StatusBarController.swift
//  Kinbo
//
//  Created by muge on 2026/4/15.
//

import Cocoa
import Combine

class StatusBarController: NSObject, NSMenuDelegate {
    
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let soundEngine: SoundEngine
    private let eventTapManager: EventTapManager
    private let settingsStorage = SettingsStorage()
    private let volumeManager = VolumeManager.shared
    private var volumeMenuItem: NSMenuItem!
    private var keyVolumeSlider: NSSlider?
    private var mouseVolumeSlider: NSSlider?
    private var isMuted = false
    private var isVisualizationEnabled = true
    private var visualizationMenuItem: NSMenuItem?
    private var previousVolume: Float = 1.0
    private var previousMouseVolume: Float = 1.0
    private var volumeObserver: NSObjectProtocol?
    private var permissionCancellable: AnyCancellable?
    private var permissionMenuItem: NSMenuItem?

    init(soundEngine: SoundEngine, eventTapManager: EventTapManager) {
        self.soundEngine = soundEngine
        self.eventTapManager = eventTapManager
        
        super.init()
        
        // 初始化之前的音量值
        self.previousVolume = soundEngine.getVolume()
        self.previousMouseVolume = soundEngine.getMouseSoundVolume()
        
        // 加载可视化状态
        self.isVisualizationEnabled = settingsStorage.loadVisualizationEnabled()
        
        // 监听音量变化通知
        volumeObserver = NotificationCenter.default.addObserver(
            forName: VolumeManager.volumeChangedNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let self = self,
                  let keyVolume = notification.userInfo?["keyVolume"] as? Float,
                  let mouseVolume = notification.userInfo?["mouseVolume"] as? Float else {
                return
            }
            self.updateSliders(keyVolume: keyVolume, mouseVolume: mouseVolume)
        }
        
        setupStatusBar()
        setupMenu()
        setupPermissionObserver()
    }

    private func setupPermissionObserver() {
        permissionCancellable = PermissionManager.shared.$hasPermission
            .sink { [weak self] hasPermission in
                self?.updateStatusBarIcon(hasPermission: hasPermission)
                self?.updatePermissionMenuItem(hasPermission: hasPermission)
            }
    }

    private func updatePermissionMenuItem(hasPermission: Bool) {
        if hasPermission {
            // 移除权限菜单项
            if let menu = statusItem.menu, let item = permissionMenuItem {
                menu.removeItem(item)
                permissionMenuItem = nil
            }
        } else {
            // 添加权限菜单项（如果还没有）
            if permissionMenuItem == nil, let menu = statusItem.menu {
                let item = NSMenuItem(
                    title: NSLocalizedString("menu_open_input_monitoring", comment: "Open Input Monitoring"),
                    action: #selector(openInputMonitoringSettings),
                    keyEquivalent: ""
                )
                item.target = self
                
                // 设置红色图标（使用 macOS 13+ 的 paletteColors API）
                if let originalImage = NSImage(systemSymbolName: "exclamationmark.triangle.fill", accessibilityDescription: nil) {
                    let config = NSImage.SymbolConfiguration(paletteColors: [.systemRed])
                    item.image = originalImage.withSymbolConfiguration(config)
                }
                
                item.toolTip = NSLocalizedString("menu_open_input_monitoring_tooltip", comment: "Click to open System Settings and enable Input Monitoring permission")
                
                // 设置红色文字
                item.attributedTitle = NSAttributedString(
                    string: item.title,
                    attributes: [.foregroundColor: NSColor.systemRed]
                )
                
                menu.insertItem(item, at: 0)
                menu.insertItem(NSMenuItem.separator(), at: 1)
                permissionMenuItem = item
            }
        }
    }

    @objc private func openInputMonitoringSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent") {
            NSWorkspace.shared.open(url)
        }
    }

    deinit {
        if let observer = volumeObserver {
            NotificationCenter.default.removeObserver(observer)
        }
        permissionCancellable?.cancel()
    }
    
    private func updateSliders(keyVolume: Float, mouseVolume: Float) {
        keyVolumeSlider?.doubleValue = Double(keyVolume)
        mouseVolumeSlider?.doubleValue = Double(mouseVolume)
    }
    
    private func createDynamicVolumeBalancingMenuItem() -> NSMenuItem {
        let menuItem = NSMenuItem(
            title: NSLocalizedString("menu_dynamic_volume_balancing", comment: "Dynamic Volume Balancing"),
            action: #selector(toggleDynamicVolumeBalancing(_:)),
            keyEquivalent: ""
        )
        menuItem.target = self
        menuItem.state = soundEngine.getDynamicVolumeBalancing() ? .on : .off
        menuItem.toolTip = NSLocalizedString("help_dynamic_volume_balancing_desc", comment: "Adjust keyboard and mouse volume when system volume changes to maintain consistent perceived loudness.")
        menuItem.image = NSImage(systemSymbolName: "ear.badge.checkmark", accessibilityDescription: nil)
        
        return menuItem
    }
    
    @objc private func toggleDynamicVolumeBalancing(_ sender: NSMenuItem) {
        let isEnabled = !soundEngine.getDynamicVolumeBalancing()
        soundEngine.setDynamicVolumeBalancing(isEnabled)
        sender.state = isEnabled ? .on : .off
    }
    
    private func setupStatusBar() {
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "keyboard", accessibilityDescription: NSLocalizedString("accessibility_keyboard", comment: "Kinbo"))
            updateStatusBarIcon()
        }
    }

    func updateStatusBarIcon(hasPermission: Bool = false) {
        if let button = statusItem.button {
            if hasPermission {
                button.image = NSImage(systemSymbolName: "keyboard", accessibilityDescription: NSLocalizedString("accessibility_keyboard", comment: "Kinbo"))
            } else {
                let config = NSImage.SymbolConfiguration(pointSize: 14, weight: .regular)
                let keyboardImage = NSImage(systemSymbolName: "keyboard", accessibilityDescription: nil)?.withSymbolConfiguration(config)
                let warningImage = NSImage(systemSymbolName: "exclamationmark.triangle.fill", accessibilityDescription: "Warning")?.withSymbolConfiguration(NSImage.SymbolConfiguration(pointSize: 8, weight: .bold))

                let combinedSize = NSSize(width: 28, height: 18)
                let combinedImage = NSImage(size: combinedSize)

                combinedImage.lockFocus()
                keyboardImage?.draw(at: NSPoint(x: 3, y: 2.5), from: .zero, operation: .sourceOver, fraction: 1.0)
                warningImage?.draw(at: NSPoint(x: 15, y: 0), from: .zero, operation: .sourceOver, fraction: 1.0)
                combinedImage.unlockFocus()

                combinedImage.isTemplate = true
                button.image = combinedImage
            }
        }
    }

    fileprivate func createProfileMenu(_ menu: NSMenu) {
        // 键盘音效子菜单
        let keyboardMenu = NSMenu(title: "Keyboards")
        let profileItems = [
            (title: NSLocalizedString("profile_alpaca", comment: "Alpaca profile"), type: SoundProfileType.alpaca),
            (title: NSLocalizedString("profile_apex_pro_tkl_v2", comment: "Apex Pro TKL v2 profile"), type: SoundProfileType.apexProTKLv2),
            (title: NSLocalizedString("profile_banana_split", comment: "Banana Split profile"), type: SoundProfileType.bananaSplit),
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
            keyboardMenu.addItem(menuItem)
        }
        
        // 设置菜单代理
        keyboardMenu.delegate = self
        
        let keyboardMenuItem = NSMenuItem(title: NSLocalizedString("menu_sound_profiles", comment: "Keyboards"), action: nil, keyEquivalent: "")
        keyboardMenuItem.image = NSImage(systemSymbolName: "keyboard", accessibilityDescription: nil)
        keyboardMenuItem.submenu = keyboardMenu
        menu.addItem(keyboardMenuItem)
        
        // 鼠标音效子菜单
        let mouseMenu = NSMenu(title: NSLocalizedString("menu_mouse_profiles", comment: "Mouses"))
        let mouseItems = [
            (title: "G502x Wireless", type: "g502x"),
            (title: "Click", type: "normal"),
        ]
        
        let currentMouseProfile = soundEngine.getCurrentMouseProfile()
        for item in mouseItems {
            let menuItem = NSMenuItem(title: item.title, action: #selector(changeMouseProfile(_:)), keyEquivalent: "")
            menuItem.target = self
            menuItem.state = item.type == currentMouseProfile ? .on : .off
            menuItem.representedObject = item.type
            mouseMenu.addItem(menuItem)
        }
        
        // 设置菜单代理
        mouseMenu.delegate = self
        
        let mouseMenuItem = NSMenuItem(title: NSLocalizedString("menu_mouse_profiles", comment: "Mouse menu"), action: nil, keyEquivalent: "")
        mouseMenuItem.image = NSImage(systemSymbolName: "computermouse", accessibilityDescription: nil)
        mouseMenuItem.submenu = mouseMenu
        menu.addItem(mouseMenuItem)
        
        menu.addItem(NSMenuItem.separator())
    }
    
    fileprivate func createKeyVolumeMenu(_ menu: NSMenu) {
        // 键盘声音分组标题
        let keyboardSoundTitle = NSLocalizedString("menu_keyboard_sound", comment: "Keyboard sound group title")
        let keyboardSoundTitleItem = NSMenuItem(title: keyboardSoundTitle, action: nil, keyEquivalent: "")
        keyboardSoundTitleItem.isEnabled = false
        keyboardSoundTitleItem.attributedTitle = NSAttributedString(string: keyboardSoundTitle, attributes: [
            .font: NSFont.systemFont(ofSize: 11, weight: .medium),
            .foregroundColor: NSColor.secondaryLabelColor
        ])
        menu.addItem(keyboardSoundTitleItem)
        
        // 创建音量滑块
        let keyVolumeSlider = NSSlider()
        keyVolumeSlider.sliderType = .linear
        keyVolumeSlider.minValue = 0.0
        keyVolumeSlider.maxValue = 1.0
        keyVolumeSlider.doubleValue = Double(soundEngine.getVolume())
        keyVolumeSlider.target = self
        keyVolumeSlider.action = #selector(keyVolumeSliderChanged(_:))
        keyVolumeSlider.controlSize = .small
        self.keyVolumeSlider = keyVolumeSlider
        
        // 监听鼠标释放事件
        keyVolumeSlider.target = self
        keyVolumeSlider.action = #selector(keyVolumeSliderChanged(_:))
        keyVolumeSlider.sendAction(on: [.leftMouseUp])
        
        // 创建容器视图，包含音量图标和滑块
        let containerView = NSView(frame: NSRect(x: 0, y: 0, width: 220, height: 24))
        
        // 创建音量图标按钮
        let volumeIconButton = NSButton(frame: NSRect(x: 16, y: 2, width: 20, height: 20))
        volumeIconButton.bezelStyle = .inline
        volumeIconButton.isBordered = false
        volumeIconButton.target = self
        volumeIconButton.action = #selector(toggleKeyVolumeMute(_:))
        updateVolumeButtonIcon(volumeIconButton)
        
        // 滑块位置调整，给图标留空间
        keyVolumeSlider.frame = NSRect(x: 40, y: 2, width: 164, height: 20)
        
        containerView.addSubview(volumeIconButton)
        containerView.addSubview(keyVolumeSlider)
        
        // 创建包含滑块的自定义菜单项
        let sliderMenuItem = NSMenuItem()
        sliderMenuItem.view = containerView
        
        menu.addItem(sliderMenuItem)
    }
    
    fileprivate func createMouseVolumeMenu(_ menu: NSMenu) {
        // 鼠标声音分组标题
        let mouseSoundTitle = NSLocalizedString("menu_mouse_sound", comment: "Mouse sound group title")
        let mouseSoundTitleItem = NSMenuItem(title: mouseSoundTitle, action: nil, keyEquivalent: "")
        mouseSoundTitleItem.isEnabled = false
        mouseSoundTitleItem.attributedTitle = NSAttributedString(string: mouseSoundTitle, attributes: [
            .font: NSFont.systemFont(ofSize: 11, weight: .medium),
            .foregroundColor: NSColor.secondaryLabelColor
        ])
        menu.addItem(mouseSoundTitleItem)
        
        // 鼠标音量调节滑块
        let mouseVolumeSlider = NSSlider()
        mouseVolumeSlider.sliderType = .linear
        mouseVolumeSlider.minValue = 0.0
        mouseVolumeSlider.maxValue = 1.0
        mouseVolumeSlider.doubleValue = Double(soundEngine.getMouseSoundVolume())
        mouseVolumeSlider.target = self
        mouseVolumeSlider.action = #selector(mouseSoundVolumeChanged(_:))
        mouseVolumeSlider.controlSize = .small
        self.mouseVolumeSlider = mouseVolumeSlider
        
        // 监听鼠标释放事件
        mouseVolumeSlider.target = self
        mouseVolumeSlider.action = #selector(mouseSoundVolumeChanged(_:))
        mouseVolumeSlider.sendAction(on: [.leftMouseUp])
        
        // 创建容器视图，包含音量图标和滑块
        let mouseContainerView = NSView(frame: NSRect(x: 0, y: 0, width: 220, height: 24))
        
        // 创建音量图标按钮
        let mouseVolumeIconButton = NSButton(frame: NSRect(x: 16, y: 2, width: 20, height: 20))
        mouseVolumeIconButton.bezelStyle = .inline
        mouseVolumeIconButton.isBordered = false
        mouseVolumeIconButton.target = self
        mouseVolumeIconButton.action = #selector(toggleMouseVolumeMute(_:))
        updateMouseVolumeButtonIcon(mouseVolumeIconButton)
        mouseContainerView.addSubview(mouseVolumeIconButton)
        
        // 滑块位置调整，给图标留空间
        mouseVolumeSlider.frame = NSRect(x: 40, y: 2, width: 164, height: 20)
        
        mouseContainerView.addSubview(mouseVolumeSlider)
        
        // 创建包含滑块的自定义菜单项
        let mouseSliderMenuItem = NSMenuItem()
        mouseSliderMenuItem.view = mouseContainerView
        menu.addItem(mouseSliderMenuItem)
        
        
    }
    
    fileprivate func createLaunchAtLoginMenu(_ menu: NSMenu) {
        // 开机启动
        let launchAtLoginItem = NSMenuItem(title: NSLocalizedString("menu_launch_at_login", comment: "Launch at login menu"), action: #selector(toggleLaunchAtLogin(_:)), keyEquivalent: "")
        launchAtLoginItem.target = self
        launchAtLoginItem.state = LaunchAtLogin.shared.isEnabled() ? .on : .off
        launchAtLoginItem.image = NSImage(systemSymbolName: "power", accessibilityDescription: nil)
        menu.addItem(launchAtLoginItem)
    }
    
    fileprivate func createAboutMenu(_ menu: NSMenu) {
        // 关于
        let aboutItem = NSMenuItem(title: NSLocalizedString("menu_about", comment: "About menu item"), action: #selector(showAbout), keyEquivalent: "")
        aboutItem.target = self
        aboutItem.image = NSImage(systemSymbolName: "info.circle", accessibilityDescription: nil)
        menu.addItem(aboutItem)
        menu.addItem(NSMenuItem.separator())
    }
    
    fileprivate func createQuitMenu(_ menu: NSMenu) {
        // 退出按钮
        let quitItem = NSMenuItem(title: NSLocalizedString("menu_quit", comment: "Quit menu item"), action: #selector(quitApp), keyEquivalent: "")
        quitItem.target = self
        quitItem.image = NSImage(systemSymbolName: "x.circle", accessibilityDescription: nil)
        menu.addItem(quitItem)
    }
    
    private func setupMenu() {
        let menu = NSMenu()
        
        // 设置菜单代理
        menu.delegate = self
        
        // 音效风格子菜单
        createProfileMenu(menu)
        
        // 键盘音量子菜单
        createKeyVolumeMenu(menu)
        
        // 鼠标音量子菜单
        createMouseVolumeMenu(menu)
        // 分割线
        menu.addItem(NSMenuItem.separator())

        
        // 动态音量平衡
        let dynamicVolumeBalancingItem = createDynamicVolumeBalancingMenuItem()
        menu.addItem(dynamicVolumeBalancingItem)
        
        // 分割线
//        menu.addItem(NSMenuItem.separator())
        
        // 可视化开关
        let visualizationItem = NSMenuItem(title: NSLocalizedString("menu_visualization", comment: "Visualization"), action: #selector(toggleVisualization(_:)), keyEquivalent: "")
        visualizationItem.target = self
        visualizationItem.state = isVisualizationEnabled ? .on : .off
        visualizationItem.image = NSImage(systemSymbolName: "eye", accessibilityDescription: nil)
        menu.addItem(visualizationItem)
        visualizationMenuItem = visualizationItem
        
        // 开机启动
        createLaunchAtLoginMenu(menu)
        menu.addItem(NSMenuItem.separator())

        // 关于
        createAboutMenu(menu)
        
        // 退出按钮
        createQuitMenu(menu)
        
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
    
    @objc private func changeMouseProfile(_ sender: NSMenuItem) {
        if let mouseType = sender.representedObject as? String {
            soundEngine.setMouseProfile(mouseType)
            // 更新菜单状态
            if let submenu = sender.menu {
                for item in submenu.items {
                    if let itemType = item.representedObject as? String {
                        item.state = itemType == mouseType ? .on : .off
                    }
                }
            }
        }
    }
    

    
    @objc private func toggleVisualization(_ sender: NSMenuItem) {
        let newState = !FloatingCharacterManager.shared.isVisualizationOn()
        FloatingCharacterManager.shared.setVisualizationEnabled(newState)
        settingsStorage.saveVisualizationEnabled(newState)
        sender.state = newState ? .on : .off
        isVisualizationEnabled = newState
    }
    
    @objc private func toggleLaunchAtLogin(_ sender: NSMenuItem) {
        let isEnabled = !LaunchAtLogin.shared.isEnabled()
        LaunchAtLogin.shared.setEnabled(isEnabled)
        settingsStorage.saveLaunchAtLogin(isEnabled)
        sender.state = isEnabled ? .on : .off
    }
    
    @objc private func keyVolumeSliderChanged(_ sender: NSSlider) {
        let volumeValue = Float(sender.doubleValue)
        if volumeValue > 0 {
            isMuted = false
        }
        soundEngine.setVolume(volumeValue)
        if let containerView = sender.superview {
            for subview in containerView.subviews where subview is NSButton {
                if let button = subview as? NSButton {
                    updateVolumeButtonIcon(button)
                }
            }
        }
        soundEngine.playKeySound(for: 0, isKeyDown: true)
    }
    
    @objc private func mouseSoundVolumeChanged(_ sender: NSSlider) {
        let volumeValue = Float(sender.doubleValue)
        soundEngine.setMouseSoundVolume(volumeValue)
        previousMouseVolume = volumeValue
        soundEngine.playMouseSound(button: .left, isDown: true)
        soundEngine.isAdjustingSlider = false
        if let containerView = sender.superview {
            for subview in containerView.subviews where subview is NSButton {
                if let button = subview as? NSButton {
                    updateMouseVolumeButtonIcon(button)
                }
            }
        }
    }
    
    private func updateVolumeIcon() {
        let volume = isMuted ? 0 : soundEngine.getVolume()
        let symbolName: String
        
        if volume <= 0 {
            symbolName = "speaker.slash"
        } else if volume <= 0.33 {
            symbolName = "speaker.wave.1"
        } else if volume <= 0.66 {
            symbolName = "speaker.wave.2"
        } else {
            symbolName = "speaker.wave.3"
        }
        
        volumeMenuItem.image = NSImage(systemSymbolName: symbolName, accessibilityDescription: nil)
    }
    
    private func updateVolumeButtonIcon(_ button: NSButton) {
        let volume = isMuted ? 0 : soundEngine.getVolume()
        let symbolName: String
        
        if volume <= 0 {
            symbolName = "speaker.slash"
        } else if volume <= 0.33 {
            symbolName = "speaker.wave.1"
        } else if volume <= 0.66 {
            symbolName = "speaker.wave.2"
        } else {
            symbolName = "speaker.wave.3"
        }
        
        button.image = NSImage(systemSymbolName: symbolName, accessibilityDescription: nil)
    }
    
    private func updateMouseVolumeButtonIcon(_ button: NSButton) {
        let volume = soundEngine.getMouseSoundVolume()
        let symbolName: String
        
        if volume <= 0 {
            symbolName = "speaker.slash"
        } else if volume <= 0.33 {
            symbolName = "speaker.wave.1"
        } else if volume <= 0.66 {
            symbolName = "speaker.wave.2"
        } else {
            symbolName = "speaker.wave.3"
        }
        
        button.image = NSImage(systemSymbolName: symbolName, accessibilityDescription: nil)
    }
    
    @objc private func toggleKeyVolumeMute(_ sender: NSButton) {
        if isMuted {
            isMuted = false
            soundEngine.setVolume(previousVolume)
            soundEngine.playKeySound(for: 0, isKeyDown: true)
        } else {
            previousVolume = soundEngine.getVolume()
            isMuted = true
            soundEngine.setVolume(0)
        }
        updateVolumeButtonIcon(sender)
        if let containerView = sender.superview {
            for subview in containerView.subviews where subview is NSSlider {
                if let slider = subview as? NSSlider {
                    slider.doubleValue = isMuted ? 0 : Double(previousVolume)
                }
            }
        }
    }
    
    @objc private func toggleMouseVolumeMute(_ sender: NSButton) {
        let currentVolume = soundEngine.getMouseSoundVolume()
        if currentVolume <= 0 {
            // 恢复音量
            soundEngine.setMouseSoundVolume(previousMouseVolume)
            // 播放鼠标音以预览当前音量
            soundEngine.playMouseSound(button: .left, isDown: true)
        } else {
            // 保存当前音量
            previousMouseVolume = currentVolume
            // 静音
            soundEngine.setMouseSoundVolume(0)
        }
        updateMouseVolumeButtonIcon(sender)
        if let containerView = sender.superview {
            for subview in containerView.subviews where subview is NSSlider {
                if let slider = subview as? NSSlider {
                    slider.doubleValue = Double(soundEngine.getMouseSoundVolume())
                }
            }
        }
    }
    
    @objc private func showAbout() {
        let appName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? "Kinbo"
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        
        let aboutText = "\(appName)\nVersion \(version)\n\nCopyright © 2026 Kinbo. All rights reserved."
        
        let alert = NSAlert()
        alert.messageText = appName
        alert.informativeText = aboutText
        alert.alertStyle = .informational
        alert.addButton(withTitle: NSLocalizedString("menu_button_ok", comment: "OK button"))
        
        // 使用 App 图标
        if let appIcon = NSApp.applicationIconImage {
            alert.icon = appIcon
        }
        
        alert.runModal()
    }
    
    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }
    
    // 展开状态栏菜单
    func popUpMenu() {
        if let button = statusItem.button {
            button.performClick(nil)
        }
    }
    
    private var previewTimer: Timer?
    private var currentPreviewProfile: SoundProfileType?
    private var currentPreviewMouseProfile: String?
    private var lastPreviewTime: TimeInterval = 0
    
    // 标志，用于指示是否正在调节滑块
    var isAdjustingSlider = false
    
    // 处理菜单项高亮事件
    func menu(_ menu: NSMenu, willHighlight item: NSMenuItem?) {
        // 停止之前的预览
        stopPreview()
        
        if let item = item, let profileType = item.representedObject as? SoundProfileType {
            currentPreviewProfile = profileType
            currentPreviewMouseProfile = nil
            // 开始连续预览
            startPreview()
        } else if let item = item, let mouseProfile = item.representedObject as? String {
            currentPreviewMouseProfile = mouseProfile
            currentPreviewProfile = nil
            // 开始连续预览
            startPreview()
        }
    }
    
    // 处理菜单跟踪结束事件（鼠标移出菜单）
    func menuDidEndTracking(_ menu: NSMenu) {
        stopPreview()
    }
    
    // 开始连续预览
    private func startPreview() {
        if let profileType = currentPreviewProfile {
            // 立即播放一次
            playPreviewSound(for: profileType)
            lastPreviewTime = Date.timeIntervalSinceReferenceDate
            
            // 使用 RunLoop 模式确保定时器在菜单打开时也能工作
            previewTimer = Timer.scheduledTimer(timeInterval: 0.5, target: self, selector: #selector(previewTimerFired), userInfo: profileType, repeats: false)
            RunLoop.current.add(previewTimer!, forMode: .common)
        } else if let mouseProfile = currentPreviewMouseProfile {
            // 立即播放一次
            playPreviewMouseSound(for: mouseProfile)
            lastPreviewTime = Date.timeIntervalSinceReferenceDate
            
            // 使用 RunLoop 模式确保定时器在菜单打开时也能工作
            previewTimer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(previewMouseTimerFired), userInfo: mouseProfile, repeats: false)
            RunLoop.current.add(previewTimer!, forMode: .common)
        }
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
    
    // 鼠标预览定时器触发方法
    @objc private func previewMouseTimerFired(_ timer: Timer) {
        if let mouseProfile = timer.userInfo as? String {
            playPreviewMouseSound(for: mouseProfile)
            
            // 停止当前定时器
            timer.invalidate()
            
            // 使用随机间隔创建新的定时器
            if currentPreviewMouseProfile == mouseProfile {
                // 生成0.3-1秒之间的随机延迟
                let randomDelay = 0.3 + Double.random(in: 0...0.8)
                previewTimer = Timer.scheduledTimer(timeInterval: randomDelay, target: self, selector: #selector(previewMouseTimerFired), userInfo: mouseProfile, repeats: false)
                RunLoop.current.add(previewTimer!, forMode: .common)
            }
        }
    }
    
    // 停止预览
    private func stopPreview() {
        previewTimer?.invalidate()
        previewTimer = nil
        currentPreviewProfile = nil
        currentPreviewMouseProfile = nil
    }
    
    // 播放预览声音
    private func playPreviewSound(for profileType: SoundProfileType) {
        // 临时保存当前配置
        let currentProfile = soundEngine.getCurrentProfileType()
        // 切换到预览的配置（临时，不保存）
        soundEngine.setProfileTemporarily(profileType)
        // 随机选择一个 keyCode 来模拟整个键盘
        let randomKeyCode = UInt16(Int.random(in: 0...127))
        // 播放按键声音 (keydown)
        soundEngine.playKeySound(for: randomKeyCode, isKeyDown: true)
        // 播放释放声音 (keyup)，然后恢复配置
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            guard let self = self else { return }
            // 确保仍然使用预览配置播放 keyup
            soundEngine.playKeySound(for: randomKeyCode, isKeyDown: false)
            // 恢复原来的配置
            soundEngine.setProfileTemporarily(currentProfile)
        }
    }
    
    // 播放预览鼠标声音
    private func playPreviewMouseSound(for mouseProfile: String) {
        // 临时保存当前配置
        let currentMouseProfile = soundEngine.getCurrentMouseProfile()
        // 切换到预览的配置（临时，不保存）
        soundEngine.setMouseProfileTemporarily(mouseProfile)
        // 随机选择一个鼠标按键
        let mouseButtons: [CGMouseButton] = [.left, .right, .center]
        let randomButton = mouseButtons.randomElement() ?? .left
        // 播放鼠标按下声音
        soundEngine.playMouseSound(button: randomButton, isDown: true)
        // 播放鼠标释放声音，然后恢复配置
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            guard let self = self else { return }
            // 确保仍然使用预览配置播放释放声音
            soundEngine.playMouseSound(button: randomButton, isDown: false)
            // 恢复原来的配置
            soundEngine.setMouseProfileTemporarily(currentMouseProfile)
        }
    }
    
    // 处理菜单关闭事件
    func menuDidClose(_ menu: NSMenu) {
        stopPreview()
    }
}
