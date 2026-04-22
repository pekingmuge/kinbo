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
    public var statusBarController: StatusBarController?
    private var permissionCheckTimer: Timer?
    private var permissionWasGranted = false
    private var onboardingWindowController: OnboardingWindowController?
    private let settingsStorage = SettingsStorage()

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
        let hasCompletedOnboarding = settingsStorage.loadHasCompletedOnboarding()
        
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
            _ = eventTapManager?.startListening()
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