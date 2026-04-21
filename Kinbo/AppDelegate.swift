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

        if isTrusted {
            eventTapManager?.startListening()
            stopPermissionCheckTimer()
        } else {
            if !hasPromptedForPermission {
                hasPromptedForPermission = true
                requestAccessibilityPermission()
            }
            eventTapManager?.startListening()
            startPermissionCheckTimer()
        }
    }

    private func requestAccessibilityPermission() {
        // 首先尝试使用系统提示请求权限
        let systemPromptOptions: [String: Any] = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        let isTrustedAfterSystemPrompt = AXIsProcessTrustedWithOptions(systemPromptOptions as CFDictionary)

        if !isTrustedAfterSystemPrompt {
            // 如果系统提示被取消，说明应用已在列表中但未勾选，弹出自定义提示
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
            let options: [String: Any] = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: false]
            let isTrusted = AXIsProcessTrustedWithOptions(options as CFDictionary)
            if isTrusted {
                self?.eventTapManager?.restartListening()
                self?.stopPermissionCheckTimer()
            }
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
