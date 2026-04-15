//
//  StatusBarController.swift
//  SuperKeyboard
//
//  Created by muge on 2026/4/15.
//

import Cocoa
import SwiftUI

class StatusBarController {
    
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private var popover = NSPopover()
    private let soundEngine: SoundEngine
    private let eventTapManager: EventTapManager
    
    init(soundEngine: SoundEngine, eventTapManager: EventTapManager) {
        self.soundEngine = soundEngine
        self.eventTapManager = eventTapManager
        
        setupStatusBar()
        setupPopover()
    }
    
    private func setupStatusBar() {
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "keyboard", accessibilityDescription: "SuperKeyboard")
            button.action = #selector(togglePopover)
            button.target = self
        }
    }
    
    private func setupPopover() {
        let settingsView = SettingsView(
            soundEngine: soundEngine,
            eventTapManager: eventTapManager
        )
        
        popover.contentViewController = NSHostingController(rootView: settingsView)
        popover.behavior = .transient
        popover.contentSize = NSSize(width: 300, height: 200)
    }
    
    @objc private func togglePopover() {
        if popover.isShown {
            popover.performClose(nil)
        } else {
            if let button = statusItem.button {
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            }
        }
    }
}
