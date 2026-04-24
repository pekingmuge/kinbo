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
            
            if isCommandKey {
                let isKeyDown = currentFlags.contains(.maskCommand)
                manager.keyCallback(CGKeyCode(keyCode), isKeyDown)
                if isKeyDown, let character = FloatingCharacterManager.shared.convertKeyCodeToCharacter(CGKeyCode(keyCode)) {
                    FloatingCharacterManager.shared.showCharacter(character)
                }
            }
            
            if isShiftKey {
                let isKeyDown = currentFlags.contains(.maskShift)
                manager.keyCallback(CGKeyCode(keyCode), isKeyDown)
                if isKeyDown, let character = FloatingCharacterManager.shared.convertKeyCodeToCharacter(CGKeyCode(keyCode)) {
                    FloatingCharacterManager.shared.showCharacter(character)
                }
            }
            
            if isOptionKey {
                let isKeyDown = currentFlags.contains(.maskAlternate)
                manager.keyCallback(CGKeyCode(keyCode), isKeyDown)
                if isKeyDown, let character = FloatingCharacterManager.shared.convertKeyCodeToCharacter(CGKeyCode(keyCode)) {
                    FloatingCharacterManager.shared.showCharacter(character)
                }
            }
            
            if isControlKey {
                let isKeyDown = currentFlags.contains(.maskControl)
                manager.keyCallback(CGKeyCode(keyCode), isKeyDown)
                if isKeyDown, let character = FloatingCharacterManager.shared.convertKeyCodeToCharacter(CGKeyCode(keyCode)) {
                    FloatingCharacterManager.shared.showCharacter(character)
                }
            }
            
            if isCapsLockKey {
                let isKeyDown = currentFlags.contains(.maskAlphaShift)
                manager.keyCallback(CGKeyCode(keyCode), isKeyDown)
                if isKeyDown, let character = FloatingCharacterManager.shared.convertKeyCodeToCharacter(CGKeyCode(keyCode)) {
                    FloatingCharacterManager.shared.showCharacter(character)
                }
            }
                        
            manager.previousFlags = currentFlags
        } else {
            manager.keyCallback(CGKeyCode(keyCode), type == .keyDown)
            
            // 显示敲击的字符
            if type == .keyDown {
                if let character = FloatingCharacterManager.shared.convertKeyCodeToCharacter(CGKeyCode(keyCode)) {
                    FloatingCharacterManager.shared.showCharacter(character)
                }
            }
        }
        
        return Unmanaged.passRetained(event)
    }
}