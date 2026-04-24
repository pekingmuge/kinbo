//
//  FloatingCharacterManager.swift
//  Kinbo
//
//  Created by muge on 2026/4/23.
//

import Cocoa
import Carbon

class FloatingCharacterManager {
    
    static let shared = FloatingCharacterManager()
    
    private var characterViewController: FloatingCharacterViewController?
    private var characterPanel: NSPanel?
    private var isDragging = false
    private var lastPosition: CGPoint?
    private var isVisualizationEnabled = true
    
    private init() {}
    
    func setup() {
        print("[FloatingCharacter] setup() called")
        
        // 使用 NSPanel 而不是 NSWindow，更适合浮动显示
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 120, height: 60), // 最小宽度
            styleMask: [.nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        
        // 配置面板
        panel.isOpaque = false
        panel.backgroundColor = NSColor.clear
        panel.level = .floating
        panel.hasShadow = false
        panel.isMovable = true
        panel.isReleasedWhenClosed = false
        panel.ignoresMouseEvents = false
//        panel.collectionBehavior = [NSWindow.CollectionBehavior.canJoinAllSpaces, NSWindow.CollectionBehavior.stationary, NSWindow.CollectionBehavior.fullScreenAuxiliary]
        panel.hidesOnDeactivate = false
        panel.becomesKeyOnlyIfNeeded = true
        panel.titleVisibility = NSWindow.TitleVisibility.hidden
        panel.titlebarAppearsTransparent = true
        panel.isMovableByWindowBackground = true
        panel.animationBehavior = .none
        
        // 定位面板到屏幕底部正中央
        if let screen = NSScreen.main {
            let screenFrame = screen.frame
            let panelWidth: CGFloat = 120 // 最小宽度
            let panelHeight: CGFloat = 60
            let screenCenterX = screenFrame.origin.x + screenFrame.size.width / 2
            let panelX = screenCenterX - panelWidth / 2
            let panelY = 120.0
            
            panel.setFrame(NSRect(x: panelX, y: panelY, width: panelWidth, height: panelHeight), display: true)
            print("[FloatingCharacter] Panel positioned to: x=\(panelX), y=\(panelY)")
        }
        
        // 创建浮动字符视图控制器
        let viewController = FloatingCharacterViewController()
        panel.contentViewController = viewController
        
        characterViewController = viewController
        characterPanel = panel
        
        NotificationCenter.default.addObserver(
            forName: NSWindow.didMoveNotification,
            object: panel,
            queue: .main
        ) { [weak self] _ in
            if let frame = self?.characterPanel?.frame {
                self?.lastPosition = CGPoint(x: frame.origin.x, y: frame.origin.y)
            }
        }
        
        // 显示面板
        panel.orderFrontRegardless()
        print("[FloatingCharacter] Panel ordered front, isVisible=\(panel.isVisible)")
    }
    
    func showCharacter(_ character: String) {
        guard isVisualizationEnabled else { return }
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self, let panel = self.characterPanel else { return }
            
            if let position = self.lastPosition {
                panel.setFrameOrigin(position)
            } else if let screen = NSScreen.main {
                let screenFrame = screen.frame
                let panelWidth: CGFloat = 120 // 最小宽度
                let screenCenterX = screenFrame.origin.x + screenFrame.size.width / 2
                let panelX = screenCenterX - panelWidth / 2
                let panelY = 120.0
                self.lastPosition = NSPoint(x: panelX, y: panelY)
                panel.setFrameOrigin(NSPoint(x: panelX, y: panelY))
            }
            
            panel.orderFrontRegardless()
            
            if let characterViewController = self.characterViewController {
                let location = CGPoint(x: panel.frame.width / 2, y: panel.frame.height / 2)
                characterViewController.showCharacter(character, at: location)
                
                // 强制面板调整大小以适应内容
                panel.contentView?.needsLayout = true
                panel.contentView?.layoutSubtreeIfNeeded()
                if let contentSize = panel.contentView?.fittingSize {
                    let newWidth = max(contentSize.width + 32, 120) // 最小宽度 120，加上左右 padding
                    let newHeight = max(contentSize.height + 20, 60) // 最小高度 60，加上上下 padding
                    let currentFrame = panel.frame
                    panel.setFrame(NSRect(x: currentFrame.origin.x, y: currentFrame.origin.y, width: newWidth, height: newHeight), display: true)
                    
                    // 重新定位到中心
                    if let screen = NSScreen.main, let position = self.lastPosition {
                        let screenFrame = screen.frame
                        let screenCenterX = screenFrame.origin.x + screenFrame.size.width / 2
                        let newPanelX = screenCenterX - newWidth / 2
                        panel.setFrame(NSRect(x: newPanelX, y: position.y, width: newWidth, height: newHeight), display: true)
                        self.lastPosition = NSPoint(x: newPanelX, y: position.y)
                    }
                }
            }
        }
    }
    
    func savePosition(_ position: CGPoint) {
        lastPosition = position
    }
    
    func hide() {
        DispatchQueue.main.async { [weak self] in
            self?.characterViewController?.hideCharacter()
        }
    }
    
    func setVisualizationEnabled(_ enabled: Bool) {
        isVisualizationEnabled = enabled
        if !enabled {
            hide()
        }
    }
    
    func isVisualizationOn() -> Bool {
        return isVisualizationEnabled
    }
    
    func convertKeyCodeToCharacter(_ keyCode: CGKeyCode) -> String? {
        let keyMap: [CGKeyCode: String] = [
            0: "A", 1: "S", 2: "D", 3: "F", 4: "H", 5: "G", 6: "Z", 7: "X", 8: "C", 9: "V",
            11: "B", 12: "Q", 13: "W", 14: "E", 15: "R", 16: "Y", 17: "T",
            18: "1", 19: "2", 20: "3", 21: "4", 22: "6", 23: "5", 24: "=", 25: "9", 26: "7",
            27: "-", 28: "8", 29: "0", 30: "]", 31: "O", 32: "U", 33: "[",
            34: "I", 35: "P",
            36: "Enter⏎",
            37: "L", 38: "J", 39: "'", 40: "K", 41: ";",
            42: "\\", 43: ",", 44: "/", 45: "N", 46: "M", 47: ".",
            48: "Tab ⇥", 49: "Space", 50: "`", 51: "⌫ Delete",
            53: "Esc",
            55: "⌘", 56: "⇧", 57: "⇪", 58: "⌥", 59: "⌃",
            60: "⇧", 61: "⌥", 62: "⌃", 54: "⌘", // right
            63: "Fn",
            96: "F5", 97: "F6", 98: "F7", 99: "F3", 100: "F8", 101: "F9",
            102: "F11", 103: "F11", 104: "F14", 106: "F10", 107: "F12",
            109: "F10", 110: "F16", 111: "F12", 112: "F14",
            118: "F4", 119: "F2", 120: "F2", 121: "F3", 122: "F1",
            123: "←", 124: "→", 125: "↓", 126: "↑"
        ]
        return keyMap[keyCode]
    }
}
