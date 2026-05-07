//
//  OnboardingView.swift
//  Kinbo
//
//  Created by muge on 2026/4/22.
//

import SwiftUI
import AppKit
import CoreGraphics

struct OnboardingView: View {
    @State private var currentPage = 0
    @State private var isPresented = true
    @State private var isGoingBack = false
    
    var onComplete: (() -> Void)? = nil
    
    private let settingsStorage = SettingsStorage()
    
    private let totalPages = 3
    
    private var hasPermission: Bool {
        CGPreflightListenEventAccess()
    }
    
    private var buttonText: String {
        if currentPage == totalPages - 1 {
            return Localized.onboardingButtonFinish
        } else if currentPage == 1 {
            return hasPermission ? Localized.onboardingButtonContinue : Localized.onboardingButtonOpenSettings
        } else {
            return Localized.onboardingButtonNext
        }
    }
    
    private func openSystemSettings() {
        // 直接打开系统设置的隐私与安全页面
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent") {
            NSWorkspace.shared.open(url)
        }
    }
    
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
            Text(Localized.onboardingPageIndicator(currentPage + 1, totalPages))
                .font(.system(size: 13))
                .foregroundColor(.secondary)
                .padding(.bottom, 20)
            
            // Navigation Buttons
            HStack(spacing: 20) {
                if currentPage > 0 && currentPage < totalPages - 1 {
                    Button(action: {
                        // 先设置方向，再执行动画
                        isGoingBack = true
                        withAnimation(.easeInOut(duration: 0.3)) {
                            currentPage -= 1
                        }
                    }) {
                        Text(Localized.onboardingButtonBack)
                            .frame(width: 100)
                    }
                    .foregroundStyle(.secondary)
                    .buttonStyle(PlainButtonStyle())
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
                        if hasPermission {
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
                        .padding(6.0)
                }
                .buttonStyle(.borderedProminent)
                .cornerRadius(64)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .onAppear {
            // 如果已授权，直接跳转到第3页
            if hasPermission {
                currentPage = 2
            }
        }
        .frame(width: 480, height: 600)
    }
}

struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView()
    }
}
