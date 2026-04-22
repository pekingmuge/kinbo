//
//  OnboardingPage2View.swift
//  Kinbo
//
//  Created by muge on 2026/4/22.
//

import SwiftUI
import AppKit

struct OnboardingPage2View: View {
    @State private var hasInputMonitoringPermission = false
    @State private var permissionCheckTimer: Timer? = nil
    
    fileprivate func stepWords(num: String, _ words: String) -> HStack<TupleView<(ZStack<TupleView<(some View, Text)>>, some View)>> {
        return HStack(alignment: .center) {
            ZStack {
                Circle()
                    .frame(width: 24, height: 24)
                    .foregroundColor(Color("KinboOrange"))
                Text(num)
                    .foregroundColor(.white)
                    .font(.system(size: 14, weight: .bold))
            }
            Text(words)
                .font(.system(size: 13))
                .padding(.leading, 12)
        }
    }
    
    private func checkInputMonitoringPermission() {
        let options: [String: Any] = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: false]
        hasInputMonitoringPermission = AXIsProcessTrustedWithOptions(options as CFDictionary)
    }
    
    var body: some View {
        VStack(spacing: 25) {
            Spacer()
            
            Image(systemName: hasInputMonitoringPermission ? "checkmark.shield.fill" : "gear.badge.checkmark")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 40, height: 40)
                .foregroundColor(hasInputMonitoringPermission ? Color("KinboGreen") : Color("KinboOrange"))
            
            Text("Input Monitoring")
                .font(.system(size: 18, weight: .bold))
                .multilineTextAlignment(.center)
            
            Text("Kinbo runs entirely on your Mac and uses keystrokes only for sound effects.\nNothing you type leaves your device.")
                .font(.system(size: 12))
                .multilineTextAlignment(.center)
                .frame(width: 360)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 20)
                .foregroundStyle(.secondary)
                .lineSpacing(4)
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(Color("KinboGreen"))
                    Text("Detect normal typing")
                        .font(.system(size: 13))
                }
                
                HStack {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(Color("KinboRed"))
                    Text("No passwords")
                        .font(.system(size: 13))
                }
            }
            .padding(.horizontal, 40)
            
            if hasInputMonitoringPermission {
                // 已授权状态
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(Color("KinboGreen"))
                            .font(.system(size: 24))
                        Text("已授权")
                            .font(.system(size: 18, weight: .bold))
                            .padding(.leading, 12)
                    }
                    Text("Input Monitoring 权限已成功启用，Kinbo 可以正常监听键盘输入。")
                        .font(.system(size: 13))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 40)
                .padding(.vertical, 20)
                .background(RoundedRectangle(cornerRadius: 10).fill(Color("KinboLightGray")))
                .padding(.horizontal, 20)
            } else {
                // 未授权状态，显示步骤
                VStack(alignment: .leading, spacing: 12) {
                    stepWords(num: "1", "Click \"Open System Settings\" below")
                    stepWords(num: "2", "Click the + button in the bottom-left corner")
                    stepWords(num: "3", "Select Kinbo from the Applications list")
                    stepWords(num: "4", "Enable the toggle switch next to Kinbo")
                }
                .padding(.horizontal, 40)
                .padding(.vertical, 20)
                .background(RoundedRectangle(cornerRadius: 10).fill(Color("KinboLightGray")))
                .padding(.horizontal, 20)
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            // 开始定期检查权限状态
            checkInputMonitoringPermission()
            permissionCheckTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                checkInputMonitoringPermission()
            }
        }
        .onDisappear {
            // 停止定时器
            permissionCheckTimer?.invalidate()
        }
    }
}

struct OnboardingPage2View_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingPage2View()
    }
}
