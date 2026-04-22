//
//  LocalizableManager.swift
//  Kinbo
//
//  Created by muge on 2026/4/23.
//

import Foundation

struct Localized {
    static func string(_ key: String) -> String {
        return NSLocalizedString(key, comment: "")
    }

    static func string(_ key: String, _ value: CVarArg) -> String {
        return String(format: NSLocalizedString(key, comment: ""), value)
    }

    static func string(_ key: String, _ value1: CVarArg, _ value2: CVarArg) -> String {
        return String(format: NSLocalizedString(key, comment: ""), value1, value2)
    }

    // Onboarding Buttons
    static var onboardingButtonFinish: String { string("onboarding_button_finish") }
    static var onboardingButtonContinue: String { string("onboarding_button_continue") }
    static var onboardingButtonOpenSettings: String { string("onboarding_button_open_settings") }
    static var onboardingButtonNext: String { string("onboarding_button_next") }
    static var onboardingButtonBack: String { string("onboarding_button_back") }
    static func onboardingPageIndicator(_ current: Int, _ total: Int) -> String {
        return string("onboarding_page_indicator", current, total)
    }

    // Onboarding Page 1
    static var onboardingPage1Title: String { string("onboarding_page1_title") }
    static var onboardingPage1Slogan: String { string("onboarding_page1_slogan") }
    static var onboardingPage1FeatureSpatialAudio: String { string("onboarding_page1_feature_spatial_audio") }
    static var onboardingPage1FeatureKeyboard: String { string("onboarding_page1_feature_keyboard") }
    static var onboardingPage1FeatureSafe: String { string("onboarding_page1_feature_safe") }

    // Onboarding Page 2
    static var onboardingPage2Title: String { string("onboarding_page2_title") }
    static var onboardingPage2Description: String { string("onboarding_page2_description") }
    static var onboardingPage2DetectNormalTyping: String { string("onboarding_page2_detect_normal_typing") }
    static var onboardingPage2NoPasswords: String { string("onboarding_page2_no_passwords") }
    static var onboardingPage2Authorized: String { string("onboarding_page2_authorized") }
    static var onboardingPage2AuthorizedDescription: String { string("onboarding_page2_authorized_description") }
    static var onboardingPage2Step1: String { string("onboarding_page2_step1") }
    static var onboardingPage2Step2: String { string("onboarding_page2_step2") }
    static var onboardingPage2Step3: String { string("onboarding_page2_step3") }
    static var onboardingPage2Step4: String { string("onboarding_page2_step4") }

    // Onboarding Page 3
    static var onboardingPage3Title: String { string("onboarding_page3_title") }
    static var onboardingPage3Description: String { string("onboarding_page3_description") }
}