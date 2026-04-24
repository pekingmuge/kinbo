//
//  EventTapManager.swift
//  Kinbo
//
//  Created by muge on 2026/4/15.
//

import Cocoa
import Carbon

class EventTapManager {
    
    typealias KeyEventCallback = (CGKeyCode, Bool) -> Void
    typealias MouseEventCallback = (CGMouseButton, Bool) -> Void
    
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private let keyCallback: KeyEventCallback
    private let mouseCallback: MouseEventCallback
    private var previousFlags: CGEventFlags = []
    private var isListening = false
    private var currentModifierKeys: String = ""
    private var pressedCharacters: [String] = []
    
    init(keyCallback: @escaping KeyEventCallback, mouseCallback: @escaping MouseEventCallback) {
        self.keyCallback = keyCallback
        self.mouseCallback = mouseCallback
    }
    
    func startListening() -> Bool {
        guard !isListening else {
            return true
        }
        
        // 监听键盘和鼠标事件
        let keyboardEvents: CGEventMask = (1 << CGEventType.keyDown.rawValue) | (1 << CGEventType.keyUp.rawValue) | (1 << CGEventType.flagsChanged.rawValue)
        let mouseEvents: CGEventMask = (1 << CGEventType.leftMouseDown.rawValue) | (1 << CGEventType.leftMouseUp.rawValue) |
                                        (1 << CGEventType.rightMouseDown.rawValue) | (1 << CGEventType.rightMouseUp.rawValue) |
                                        (1 << CGEventType.otherMouseDown.rawValue) | (1 << CGEventType.otherMouseUp.rawValue)
        let eventsOfInterest = keyboardEvents | mouseEvents
        
        // 确保在主线程上创建事件点击
        var eventTap: CFMachPort? = nil
        var runLoopSource: CFRunLoopSource? = nil
        
        if Thread.isMainThread {
            eventTap = createEventTap(eventsOfInterest: eventsOfInterest)
            if let eventTap = eventTap {
                runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0)
                if let runLoopSource = runLoopSource {
                    CFRunLoopAddSource(
                        CFRunLoopGetCurrent(),
                        runLoopSource,
                        .commonModes
                    )
                    CGEvent.tapEnable(tap: eventTap, enable: true)
                }
            }
        } else {
            // 如果不在主线程，切换到主线程创建
            DispatchQueue.main.sync {
                eventTap = self.createEventTap(eventsOfInterest: eventsOfInterest)
                if let eventTap = eventTap {
                    runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0)
                    if let runLoopSource = runLoopSource {
                        CFRunLoopAddSource(
                            CFRunLoopGetCurrent(),
                            runLoopSource,
                            .commonModes
                        )
                        CGEvent.tapEnable(tap: eventTap, enable: true)
                    }
                }
            }
        }
        
        guard let eventTap = eventTap else {
            return false
        }
        
        self.eventTap = eventTap
        self.runLoopSource = runLoopSource
        isListening = true
        return true
    }
    
    private func createEventTap(eventsOfInterest: CGEventMask) -> CFMachPort? {
        // 尝试使用不同的事件点击配置
        // 首先尝试使用.cgSessionEventTap和.kCGEventTapOptionListenOnly选项
        var eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .listenOnly,
            eventsOfInterest: eventsOfInterest,
            callback: EventTapManager.eventTapCallback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        )
        
        if eventTap == nil {
            // 如果.cgSessionEventTap失败，尝试使用.cgAnnotatedSessionEventTap
            eventTap = CGEvent.tapCreate(
                tap: .cgAnnotatedSessionEventTap,
                place: .headInsertEventTap,
                options: .listenOnly,
                eventsOfInterest: eventsOfInterest,
                callback: EventTapManager.eventTapCallback,
                userInfo: Unmanaged.passUnretained(self).toOpaque()
            )
        }
        
        if eventTap == nil {
            // 最后尝试使用.defaultTap选项
            eventTap = CGEvent.tapCreate(
                tap: .cgSessionEventTap,
                place: .headInsertEventTap,
                options: .defaultTap,
                eventsOfInterest: eventsOfInterest,
                callback: EventTapManager.eventTapCallback,
                userInfo: Unmanaged.passUnretained(self).toOpaque()
            )
        }
        
        return eventTap
    }
    
    func stopListening() {
        guard isListening else {
            return
        }
        
        if let eventTap = eventTap {
            CGEvent.tapEnable(tap: eventTap, enable: false)
            CFMachPortInvalidate(eventTap)
        }
        
        if let runLoopSource = runLoopSource {
            CFRunLoopRemoveSource(
                CFRunLoopGetCurrent(),
                runLoopSource,
                .commonModes
            )
        }
        
        eventTap = nil
        runLoopSource = nil
        isListening = false
    }
    
    func restartListening() -> Bool {
        stopListening()
        return startListening()
    }
    
    private func getModifierKeysString(from flags: CGEventFlags) -> String {
        var modifierKeys: [String] = []
        
        if flags.contains(.maskControl) {
            modifierKeys.append("⌃")
        }
        if flags.contains(.maskAlternate) {
            modifierKeys.append("⌥")
        }
        if flags.contains(.maskShift) {
            modifierKeys.append("⇧")
        }
        if flags.contains(.maskCommand) {
            modifierKeys.append("⌘")
        }
        
        return modifierKeys.joined()
    }
    
    private static let eventTapCallback: CGEventTapCallBack = { 
        (proxy: CGEventTapProxy, 
         type: CGEventType, 
         event: CGEvent, 
         userInfo: UnsafeMutableRawPointer?) -> Unmanaged<CGEvent>? in
        
        guard let userInfo = userInfo else { return Unmanaged.passRetained(event) }
        
        let manager = Unmanaged<EventTapManager>
            .fromOpaque(userInfo)
            .takeUnretainedValue()
        
        // 处理鼠标事件
        if type == .leftMouseDown || type == .leftMouseUp || 
           type == .rightMouseDown || type == .rightMouseUp ||
           type == .otherMouseDown || type == .otherMouseUp {
            
            let button: CGMouseButton
            switch type {
            case .leftMouseDown, .leftMouseUp:
                button = .left
            case .rightMouseDown, .rightMouseUp:
                button = .right
            case .otherMouseDown, .otherMouseUp:
                button = .center
            default:
                button = .left
            }
            
            let isDown = type == .leftMouseDown || type == .rightMouseDown || type == .otherMouseDown
            manager.mouseCallback(button, isDown)
            return Unmanaged.passRetained(event)
        }
        
        // 处理键盘事件
        guard type == .keyDown || type == .keyUp || type == .flagsChanged else {
            return Unmanaged.passRetained(event)
        }
        
        if type == .keyDown {
            let isRepeat = event.getIntegerValueField(.keyboardEventAutorepeat) != 0
            if isRepeat {
                return Unmanaged.passRetained(event)
            }
        }
        
        let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
        
        if type == .flagsChanged {
            let currentFlags = event.flags
            
            let isCommandKey = currentFlags.contains(.maskCommand) != manager.previousFlags.contains(.maskCommand)
            let isShiftKey = currentFlags.contains(.maskShift) != manager.previousFlags.contains(.maskShift)
            let isOptionKey = currentFlags.contains(.maskAlternate) != manager.previousFlags.contains(.maskAlternate)
            let isControlKey = currentFlags.contains(.maskControl) != manager.previousFlags.contains(.maskControl)
            let isCapsLockKey = currentFlags.contains(.maskAlphaShift) != manager.previousFlags.contains(.maskAlphaShift)
            
            // 检查是否有任何修饰键状态改变
            if isCommandKey || isShiftKey || isOptionKey || isControlKey || isCapsLockKey {
                // 对于修饰键，根据当前标志位状态判断是按下还是释放
                let isKeyDown = currentFlags.contains(.maskCommand) || 
                               currentFlags.contains(.maskShift) || 
                               currentFlags.contains(.maskAlternate) || 
                               currentFlags.contains(.maskControl) ||
                               currentFlags.contains(.maskAlphaShift)
                
                manager.keyCallback(CGKeyCode(keyCode), isKeyDown)
                
                // 构建当前所有按下的修饰键组合
                manager.currentModifierKeys = manager.getModifierKeysString(from: currentFlags)
                
                // 重置字符列表
                manager.pressedCharacters = []
                
                if !manager.currentModifierKeys.isEmpty {
                    FloatingCharacterManager.shared.showCharacter(manager.currentModifierKeys)
                }
            }
            
            manager.previousFlags = currentFlags
        } else {
            manager.keyCallback(CGKeyCode(keyCode), type == .keyDown)
            
            // 显示敲击的字符
            if type == .keyDown {
                if let character = FloatingCharacterManager.shared.convertKeyCodeToCharacter(CGKeyCode(keyCode)) {
                    // 构建组合键字符串
                    let currentFlags = event.flags
                    let modifierKeys = manager.getModifierKeysString(from: currentFlags)
                    
                    if !modifierKeys.isEmpty {
                        // 有修饰键时，添加字符到列表并显示所有字符
                        manager.pressedCharacters.append(character)
                        
                        // 限制字符数量，避免显示过长
                        if manager.pressedCharacters.count > 5 {
                            manager.pressedCharacters.removeFirst()
                        }
                        
                        // 构建显示字符串：修饰键+所有字符
                        let combinationString = "\(modifierKeys)+\(manager.pressedCharacters.joined(separator: " "))"
                        FloatingCharacterManager.shared.showCharacter(combinationString)
                    } else {
                        // 没有修饰键时，显示单个字符
                        FloatingCharacterManager.shared.showCharacter(character)
                    }
                }
            }
        }
        
        return Unmanaged.passRetained(event)
    }
}