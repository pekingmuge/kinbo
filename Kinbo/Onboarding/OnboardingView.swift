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
    
    private let totalPages = 3
    
    private var buttonText: String {
        if currentPage == totalPages - 1 {
            return "Finish"
        } else if currentPage == 1 {
            return "Open System Settings"
        } else {
            return "Next"
        }
    }
    
    private func openSystemSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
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
                        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
                        
                        if let appDelegate = NSApplication.shared.delegate as? AppDelegate {
                            appDelegate.checkInputMonitoringPermission()
                        }
                    } else if currentPage == 1 {
                        openSystemSettings()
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
    }
}

struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView()
    }
}
