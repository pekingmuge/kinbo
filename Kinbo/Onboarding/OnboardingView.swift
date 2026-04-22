//
//  OnboardingView.swift
//  Kinbo
//
//  Created by muge on 2026/4/22.
//

import SwiftUI
import AppKit

struct OnboardingView: View {
    @State private var currentPage = 0
    @State private var isPresented = true
    @State private var isGoingBack = false
    
    var onComplete: (() -> Void)? = nil
    
    private let settingsStorage = SettingsStorage()
    
    private let totalPages = 3
    
    @State private var hasInputMonitoringPermission = false
    
    private var buttonText: String {
        if currentPage == totalPages - 1 {
            return "Finish"
        } else if currentPage == 1 {
            return hasInputMonitoringPermission ? "Continue" : "Open System Settings"
        } else {
            return "Next"
        }
    }
    
    private func checkInputMonitoringPermission() {
        let options: [String: Any] = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: false]
        hasInputMonitoringPermission = AXIsProcessTrustedWithOptions(options as CFDictionary)
    }
    
    private func openSystemSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }
    
    @State private var permissionCheckTimer: Timer? = nil
    
    var body: some View {
        VStack(spacing: 0) {
            // 页面容器
            Group {
                switch currentPage {
                case 0:
                    OnboardingPage1View()
                case 1:
                    OnboardingPage2View()
                case 2:
                    OnboardingPage3View()
                default:
                    OnboardingPage1View()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .transition(
                .asymmetric(
                    insertion: .move(edge: isGoingBack ? .leading : .trailing),
                    removal: .move(edge: isGoingBack ? .trailing : .leading)
                )
            )
            
            // Page Indicator
            Text("\(currentPage + 1) / \(totalPages)")
                .font(.system(size: 13))
                .foregroundColor(.secondary)
                .padding(.bottom, 20)
            
            // Navigation Buttons
            HStack(spacing: 20) {
                if currentPage > 0 {
                    Button(action: {
                        // 先设置方向，再执行动画
                        isGoingBack = true
                        withAnimation(.easeInOut(duration: 0.3)) {
                            currentPage -= 1
                        }
                    }) {
                        Text("Back")
                            .frame(width: 100)
                    }
                    .foregroundStyle(.secondary)
                    .buttonStyle(PlainButtonStyle())
//                    .buttonStyle(.bordered)
//                    .cornerRadius(8)
                }
                
                Spacer()
                
                Button(action: {
                    if currentPage == totalPages - 1 {
                        // Finish
                        isPresented = false
                        settingsStorage.saveHasCompletedOnboarding(true)
                        
                        if let appDelegate = NSApplication.shared.delegate as? AppDelegate {
                            appDelegate.checkInputMonitoringPermission()
                        }
                        
                        // 调用完成回调
                        onComplete?()
                    } else if currentPage == 1 {
                        if hasInputMonitoringPermission {
                            // 已授权，继续到下一页
                            isGoingBack = false
                            withAnimation(.easeInOut(duration: 0.3)) {
                                currentPage += 1
                            }
                        } else {
                            // 未授权，打开系统设置
                            openSystemSettings()
                        }
                    } else {
                        // 先设置方向，再执行动画
                        isGoingBack = false
                        withAnimation(.easeInOut(duration: 0.3)) {
                            currentPage += 1
                        }
                    }
                }) {
                    Text(buttonText)
                        .frame(width: 160)
                }
                .buttonStyle(.borderedProminent)
                .cornerRadius(64)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .frame(width: 480, height: 600)
        .onChange(of: currentPage) {
            if $0 == 1 {
                // 在 page2 时开始检查权限
                checkInputMonitoringPermission()
                permissionCheckTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                    checkInputMonitoringPermission()
                }
            } else {
                // 离开 page2 时停止检查
                permissionCheckTimer?.invalidate()
            }
        }
    }
}

struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView()
    }
}
