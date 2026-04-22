//
//  OnboardingPage3View.swift
//  Kinbo
//
//  Created by muge on 2026/4/22.
//

import SwiftUI

struct OnboardingPage3View: View {
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Text("Ready to Go!")
                .font(.system(size: 24, weight: .bold))
                .multilineTextAlignment(.center)
            
            Text("Enjoy your enhanced typing experience! You can change sound profiles and adjust volume from the menu bar.")
                .font(.system(size: 14))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
                .fixedSize(horizontal: false, vertical: true)
            
            Image(systemName: "star.fill")
                .resizable()
                .frame(width: 100, height: 100)
                .foregroundColor(Color("KinboYellow"))
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct OnboardingPage3View_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingPage3View()
            .frame(height: 400)
    }
}
