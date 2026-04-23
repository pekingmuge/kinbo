//
//  AppDelegate.swift
//  Kinbo
//
//  Created by muge on 2026/4/15.
//

import Cocoa
import SwiftUI
import Combine

class AppDelegate: NSObject, NSApplicationDelegate {

    private var eventTapManager: EventTapManager?
    private var soundEngine: SoundEngine?
    public var statusBarController: StatusBarController?
    private var permissionCancellable: AnyCancellable?
    private var onboardingWindowController: OnboardingWindowController?
    private let settingsStorage = SettingsStorage()

    func applicationDidFinishLaunching(_ notification: Notification) {
        soundEngine = SoundEngine()

        // 初始化浮动字符管理器
        FloatingCharacterManager.shared.setup()
        
        // 加载可视化状态
        let visualizationEnabled = settingsStorage.loadVisualizationEnabled()
        FloatingCharacterManager.shared.setVisualizationEnabled(visualizationEnabled)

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
        setupPermissionManager()
    }

    private func setupPermissionManager() {
        PermissionManager.shared.startCheck()
        setupPermissionObserver()
    }

    private func setupPermissionObserver() {
        permissionCancellable = PermissionManager.shared.$hasPermission
            .sink { [weak self] hasPermission in
                guard let self = self else { return }

                if hasPermission {
                    _ = self.eventTapManager?.restartListening()
                } else {
                    self.eventTapManager?.stopListening()
                }
            }
    }
    
    private func checkOnboardingStatus() {
        let hasCompletedOnboarding = settingsStorage.loadHasCompletedOnboarding()
        
        if !hasCompletedOnboarding {
            // Show onboarding
            onboardingWindowController = OnboardingWindowController()
            onboardingWindowController?.show()
        } else {
            // Skip onboarding, check permission immediately
            // checkInputMonitoringPermission()
        }
    }

    public func checkInputMonitoringPermission() {
        if !PermissionManager.shared.hasPermission {
            // 尝试启动监听，这会触发系统的权限请求对话框
            _ = self.eventTapManager?.startListening()
            
            // 打开系统设置的输入监控页面
            if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent") {
                NSWorkspace.shared.open(url)
            }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        permissionCancellable?.cancel()
        PermissionManager.shared.stopCheck()
        eventTapManager?.stopListening()
    }
}
