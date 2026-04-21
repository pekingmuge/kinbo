//
//  AppDelegate.swift
//  Kinbo
//
//  Created by muge on 2026/4/15.
//

import Cocoa
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {

    private var eventTapManager: EventTapManager?
    private var soundEngine: SoundEngine?
    private var statusBarController: StatusBarController?
    private var permissionCheckTimer: Timer?
    private var hasPromptedForPermission = false
    private var permissionWasGranted = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        LaunchAtLogin.shared.enableIfNeeded()

        soundEngine = SoundEngine()

        eventTapManager = EventTapManager(
            keyCallback: { [weak self] keyCode, isKeyDown in
                self?.soundEngine?.playKeySound(for: keyCode, isKeyDown: isKeyDown)
            },
            mouseCallback: { [weak self] button, isDown in
                self?.soundEngine?.playMouseSound(button: button, isDown: isDown)
            }
        )

        statusBarController = StatusBarController(
            soundEngine: soundEngine!,
            eventTapManager: eventTapManager!
        )

        checkAccessibilityPermission()
    }

    private func checkAccessibilityPermission() {
        let options: [String: Any] = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: false]
        let isTrusted = AXIsProcessTrustedWithOptions(options as CFDictionary)

        permissionWasGranted = isTrusted

        if isTrusted {
            eventTapManager?.startListening()
        } else {
            // 先尝试创建eventTap，这样系统会将应用添加到辅助功能设置列表中
            eventTapManager?.startListening()
            
            if !hasPromptedForPermission {
                hasPromptedForPermission = true
                requestAccessibilityPermission()
            }
        }
        // 延迟启动定时器，给用户一些时间来响应权限请求
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            self?.startPermissionCheckTimer()
        }
    }

    private func requestAccessibilityPermission() {
        let systemPromptOptions: [String: Any] = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        let isTrustedAfterSystemPrompt = AXIsProcessTrustedWithOptions(systemPromptOptions as CFDictionary)

        if !isTrustedAfterSystemPrompt {
            showEnableAccessibilityAlert()
        }
    }

    private func showEnableAccessibilityAlert() {
        let alert = NSAlert()
        alert.messageText = NSLocalizedString("permission_title", comment: "")
        alert.informativeText = NSLocalizedString("permission_message", comment: "")
        alert.alertStyle = .warning
        alert.addButton(withTitle: NSLocalizedString("permission_button_settings", comment: ""))
        alert.addButton(withTitle: NSLocalizedString("permission_button_cancel", comment: ""))

        let response = alert.runModal()
        if response == .alertFirstButtonReturn {
            openAccessibilitySettings()
        }
    }

    private func openAccessibilitySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    private func startPermissionCheckTimer() {
        stopPermissionCheckTimer()
        permissionCheckTimer = Timer.scheduledTimer(
            withTimeInterval: 1.0,
            repeats: true
        ) { [weak self] _ in
            guard let self = self else { return }
            let options: [String: Any] = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: false]
            let isTrusted = AXIsProcessTrustedWithOptions(options as CFDictionary)
            
            // 只在权限状态发生变化时才调用start/stop
            if isTrusted != self.permissionWasGranted {
                self.permissionWasGranted = isTrusted
                if isTrusted {
                    // 权限授予时，先停止再重新开始，确保eventTap能正确创建
                    self.eventTapManager?.restartListening()
                } else {
                    self.eventTapManager?.stopListening()
                }
            }
        }
        if let timer = permissionCheckTimer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    private func stopPermissionCheckTimer() {
        permissionCheckTimer?.invalidate()
        permissionCheckTimer = nil
    }

    func applicationWillTerminate(_ notification: Notification) {
        stopPermissionCheckTimer()
        eventTapManager?.stopListening()
    }
}
