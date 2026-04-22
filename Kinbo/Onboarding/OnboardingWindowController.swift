//
//  OnboardingWindowController.swift
//  Kinbo
//
//  Created by muge on 2026/4/22.
//

import Cocoa
import SwiftUI

class OnboardingWindowController: NSWindowController, NSWindowDelegate {
    
    override init(window: NSWindow?) {
        super.init(window: window)
        setupWindow()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupWindow()
    }
    
    private func setupWindow() {
        let onboardingView = OnboardingView()
        let hostingController = NSHostingController(rootView: onboardingView)
        
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 600, height: 500),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = "Welcome to Kinbo"
        window.center()
        window.delegate = self
        window.isReleasedWhenClosed = false
        window.contentViewController = hostingController
        
        self.window = window
    }
    
    func show() {
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}