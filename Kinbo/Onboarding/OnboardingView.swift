//
//  OnboardingView.swift
//  Kinbo
//
//  Created by muge on 2026/4/22.
//

import SwiftUI

struct OnboardingView: View {
    @State private var currentPage = 0
    @State private var isPresented = true
    
    private let totalPages = 3
    
    var body: some View {
        VStack(spacing: 0) {
            // Page Content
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
            
            // Page Indicator
            Text("\(currentPage + 1) / \(totalPages)")
                .font(.system(size: 13))
                .foregroundColor(.secondary)
                .padding(.bottom, 20)
            
            // Navigation Buttons
            HStack(spacing: 20) {
                if (currentPage > 0) {
                    Button(action: {
                        if currentPage > 0 {
                            currentPage -= 1
                        }
                    }) {
                        Text("Back")
                            .frame(width: 100)
                    }
                    .disabled(currentPage == 0)
                }
                
                Spacer()
                
                Button(action: {
                if currentPage == totalPages - 1 {
                    // Finish onboarding
                    isPresented = false
                    UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
                    
                    // Check input monitoring permission after onboarding
                    if let appDelegate = NSApplication.shared.delegate as? AppDelegate {
                        appDelegate.checkInputMonitoringPermission()
                    }
                } else {
                    currentPage += 1
                }
            }) {
                    Text(currentPage == totalPages - 1 ? "Finish" : "Next")
                        .frame(width: 100)
                }
                .buttonStyle(.borderedProminent)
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
