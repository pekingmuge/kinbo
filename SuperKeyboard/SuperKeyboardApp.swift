//
//  SuperKeyboardApp.swift
//  SuperKeyboard
//
//  Created by muge on 2026/4/15.
//

import SwiftUI
import Cocoa

@main
struct SuperKeyboardApp {
    static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        
        // 创建并设置 AppDelegate
        let appDelegate = AppDelegate()
        app.delegate = appDelegate
        
        // 运行应用
        app.run()
    }
}
