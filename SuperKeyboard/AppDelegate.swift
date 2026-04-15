//
//  AppDelegate.swift
//  SuperKeyboard
//
//  Created by muge on 2026/4/15.
//

import Cocoa
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {
    
    private var eventTapManager: EventTapManager?
    private var soundEngine: SoundEngine?
    private var statusBarController: StatusBarController?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // 初始化 SoundEngine
        soundEngine = SoundEngine()
        
        // 初始化 EventTapManager
        eventTapManager = EventTapManager(
            keyCallback: { [weak self] keyCode, isKeyDown in
                if self?.statusBarController?.isSoundEnabled() == true {
                    self?.soundEngine?.playSound(for: keyCode, isKeyDown: isKeyDown)
                }
            },
            mouseCallback: { [weak self] button, isDown in
                if self?.statusBarController?.isMouseSoundEnabled() == true {
                    self?.soundEngine?.playMouseSound(isDown: isDown)
                }
            }
        )
        
        // 初始化状态栏控制器
        statusBarController = StatusBarController(
            soundEngine: soundEngine!,
            eventTapManager: eventTapManager!
        )
        
        // 检查权限
        checkAccessibilityPermission()
    }
    
    func checkAccessibilityPermission() {
        // 首先尝试创建事件监听，这会触发系统权限提示
        eventTapManager?.startListening()
        
        // 然后检查权限状态
        let options: [String: Any] = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        let isTrusted = AXIsProcessTrustedWithOptions(options as CFDictionary)
        
        if !isTrusted {
            // 显示权限提示
            showPermissionAlert()
        }
    }
    
    func showPermissionAlert() {
        let alert = NSAlert()
        alert.messageText = NSLocalizedString("permission_title", comment: "Permission alert title")
        alert.informativeText = NSLocalizedString("permission_message", comment: "Permission alert message")
        alert.addButton(withTitle: NSLocalizedString("permission_button_settings", comment: "Go to settings button"))
        alert.addButton(withTitle: NSLocalizedString("permission_button_cancel", comment: "Cancel button"))
        
        let response = alert.runModal()
        if response == .alertFirstButtonReturn {
            // 打开系统设置
            if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                NSWorkspace.shared.open(url)
            }
        }
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        eventTapManager?.stopListening()
    }
}
