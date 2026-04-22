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
        hasInputMonitoringPermission = CGPreflightListenEventAccess()
    }
    
    var body: some View {
        VStack(spacing: 25) {
            Spacer()
            
            Image(systemName: hasInputMonitoringPermission ? "checkmark.shield.fill" : "gear.badge.checkmark")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 40, height: 40)
                .foregroundColor(hasInputMonitoringPermission ? Color("KinboGreen") : Color("KinboOrange"))
            
            Text(Localized.onboardingPage2Title)
                .font(.system(size: 18, weight: .bold))
                .multilineTextAlignment(.center)

            Text(Localized.onboardingPage2Description)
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
                    Text(Localized.onboardingPage2DetectNormalTyping)
                        .font(.system(size: 13))
                }

                HStack {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(Color("KinboRed"))
                    Text(Localized.onboardingPage2NoPasswords)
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
                        Text(Localized.onboardingPage2Authorized)
                            .font(.system(size: 18, weight: .bold))
                            .padding(.leading, 12)
                    }
                    Text(Localized.onboardingPage2AuthorizedDescription)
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
                    stepWords(num: "1", Localized.onboardingPage2Step1)
                    stepWords(num: "2", Localized.onboardingPage2Step2)
                    stepWords(num: "3", Localized.onboardingPage2Step3)
                    stepWords(num: "4", Localized.onboardingPage2Step4)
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
