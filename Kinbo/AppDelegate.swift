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
    private var onboardingWindowController: OnboardingWindowController?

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

        checkOnboardingStatus()
    }
    
    private func checkOnboardingStatus() {
        let hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        
        if !hasCompletedOnboarding {
            // Show onboarding
            onboardingWindowController = OnboardingWindowController()
            onboardingWindowController?.show()
        } else {
            // Skip onboarding, check permission immediately
            checkInputMonitoringPermission()
        }
    }

    public func checkInputMonitoringPermission() {
        let isGranted = checkEventTapPermission()
        permissionWasGranted = isGranted

        if isGranted {
            _ = eventTapManager?.startListening()
        } else {
            // 尝试启动监听，这会触发系统的权限请求对话框
            let started = eventTapManager?.startListening() ?? false
            
            if !started && !hasPromptedForPermission {
                hasPromptedForPermission = true
                requestInputMonitoringPermission()
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            [weak self] in
            self?.startPermissionCheckTimer()
        }
    }

    private func checkEventTapPermission() -> Bool {
        let keyboardEvents: CGEventMask = (1 << CGEventType.keyDown.rawValue)
        let eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: keyboardEvents,
            callback: { _, _, _, _ in Unmanaged.passRetained(CGEvent(source: nil)!) },
            userInfo: nil
        )
        
        if let eventTap = eventTap {
            CFMachPortInvalidate(eventTap)
            return true
        }
        return false
    }

    private func requestInputMonitoringPermission() {
        let isGranted = checkEventTapPermission()

        if !isGranted {
            showEnableInputMonitoringAlert()
        }
    }

    private func showEnableInputMonitoringAlert() {
        let alert = NSAlert()
        alert.messageText = NSLocalizedString("permission_title", comment: "")
        alert.informativeText = NSLocalizedString("permission_message", comment: "")
        alert.alertStyle = .warning
        alert.addButton(withTitle: NSLocalizedString("permission_button_settings", comment: ""))
        alert.addButton(withTitle: NSLocalizedString("permission_button_cancel", comment: ""))

        let response = alert.runModal()
        if response == .alertFirstButtonReturn {
            openInputMonitoringSettings()
        }
    }

    private func openInputMonitoringSettings() {
        // 使用 AppleScript 打开输入监控设置
        let appleScript = """
        tell application "System Preferences"
            set current pane to pane "com.apple.preference.security"
            delay 0.5
            tell window "Security & Privacy"
                click button "Privacy" of toolbar 1
                delay 0.5
                select row 9 of table 1 of scroll area 1 of group 1
            end tell
            activate
        end tell
        """
        
        let script = NSAppleScript(source: appleScript)
        var error: NSDictionary?
        script?.executeAndReturnError(&error)
        
        if error != nil {
            // 如果 AppleScript 失败，使用备用 URL 方法
            if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security") {
                NSWorkspace.shared.open(url)
            }
        }
    }

    private func startPermissionCheckTimer() {
        stopPermissionCheckTimer()
        permissionCheckTimer = Timer.scheduledTimer(
            withTimeInterval: 1.0,
            repeats: true
        ) { [weak self] _ in
            guard let self = self else { return }
            let isGranted = self.checkEventTapPermission()
            
            if isGranted != self.permissionWasGranted {
                self.permissionWasGranted = isGranted
                if isGranted {
                    _ = self.eventTapManager?.restartListening()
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