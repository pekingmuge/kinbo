//
//  OnboardingPage1View.swift
//  Kinbo
//
//  Created by muge on 2026/4/22.
//

import SwiftUI
import AppKit

struct OnboardingPage1View: View {
    fileprivate func feature(systemName: String, feature: String) -> some View {
        return VStack(spacing: 10) {
            Image(systemName: systemName)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 40, height: 40)
            Text(feature)
                .font(.system(size: 12))
                .multilineTextAlignment(.center)
        }.frame(width: 80)
    }
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // 放置icon，用app icon
            Image(nsImage: NSImage(named: NSImage.applicationIconName) ?? NSImage())
                .resizable()
                .frame(width: 100, height: 100)
            
            VStack(spacing: 12) {
                // Kinbo文字
                Text(Localized.onboardingPage1Title)
                    .font(.system(size: 32, weight: .bold))
                    .multilineTextAlignment(.center)

                // slogan
                Text(Localized.onboardingPage1Slogan)
                    .frame(width: 280)
                    .font(.system(size: 13))
                    .lineSpacing(5)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(.secondary)
            }

            // 放置3个feature介绍
            HStack(spacing: 80) {
                feature(systemName: "keyboard.badge.eye", feature: Localized.onboardingPage1FeatureSpatialAudio)
                feature(systemName: "ear.badge.waveform", feature: Localized.onboardingPage1FeatureKeyboard)
                feature(systemName: "lock.shield", feature: Localized.onboardingPage1FeatureSafe)
            }
            .padding(.horizontal, 20)
            .foregroundStyle(.secondary)
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
#Preview {
    OnboardingPage1View()
        .environment(\.locale, Locale(identifier: "en"))
        
}

//struct OnboardingPage1View_Previews: PreviewProvider {
//    static var previews: some View {
//        OnboardingPage1View()
//            .frame(height: 400)
//    }
//}
