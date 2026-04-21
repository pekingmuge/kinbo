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
        } else {
            if !hasPromptedForPermission {
                hasPromptedForPermission = true
                requestAccessibilityPermission()
            }
            eventTapManager?.stopListening()
        }
        // 始终启动定时器以监控权限变化
        startPermissionCheckTimer()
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
            let options: [String: Any] = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: false]
            let isTrusted = AXIsProcessTrustedWithOptions(options as CFDictionary)
            print("isTrusted: \(isTrusted)")
            if isTrusted {
                self?.eventTapManager?.startListening()
            } else {
                self?.eventTapManager?.stopListening()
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
