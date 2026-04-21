//
//  EventTapManager.swift
//  Kinbo
//
//  Created by muge on 2026/4/15.
//

import Cocoa
import Carbon

class EventTapManager {
    
    typealias KeyEventCallback = (CGKeyCode, Bool) -> Void // Bool 表示是否为 keyDown 事件
    typealias MouseEventCallback = (CGMouseButton, Bool) -> Void // Bool 表示是否为 mouseDown 事件
    
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private let keyCallback: KeyEventCallback
    private let mouseCallback: MouseEventCallback
    private var previousFlags: CGEventFlags = [] // 用于跟踪之前的 flags 状态
    
    init(keyCallback: @escaping KeyEventCallback, mouseCallback: @escaping MouseEventCallback) {
        self.keyCallback = keyCallback
        self.mouseCallback = mouseCallback
    }
    
    func startListening() {
        // 先停止现有的监听
        stopListening()
        
        // 创建事件监听，同时监听键盘和鼠标事件
        let keyboardEvents: CGEventMask = (1 << CGEventType.keyDown.rawValue) | (1 << CGEventType.keyUp.rawValue) | (1 << CGEventType.flagsChanged.rawValue)
        let mouseEvents: CGEventMask = (1 << CGEventType.leftMouseDown.rawValue) | (1 << CGEventType.leftMouseUp.rawValue) |
                                        (1 << CGEventType.rightMouseDown.rawValue) | (1 << CGEventType.rightMouseUp.rawValue) |
                                        (1 << CGEventType.otherMouseDown.rawValue) | (1 << CGEventType.otherMouseUp.rawValue)
        let eventsOfInterest = keyboardEvents | mouseEvents
        
        let eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: eventsOfInterest,
            callback: EventTapManager.eventTapCallback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        )
        
        guard let eventTap = eventTap else {
            print("Failed to create event tap")
            return
        }
        
        self.eventTap = eventTap
        self.runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0)
        
        if let runLoopSource = runLoopSource {
            CFRunLoopAddSource(
                CFRunLoopGetCurrent(),
                runLoopSource,
                .commonModes
            )
        }
        
        CGEvent.tapEnable(tap: eventTap, enable: true)
        print("Event tap started successfully")
    }
    
    func stopListening() {
        print("Stopping event tap")
        
        if let eventTap = eventTap {
            CGEvent.tapEnable(tap: eventTap, enable: false)
            CFMachPortInvalidate(eventTap)
            print("Event tap invalidated")
        }
        
        if let runLoopSource = runLoopSource {
            CFRunLoopRemoveSource(
                CFRunLoopGetCurrent(),
                runLoopSource,
                .commonModes
            )
            print("Run loop source removed")
        }
        
        eventTap = nil
        runLoopSource = nil
        print("Event tap stopped completely")
    }
    
    func restartListening() {
        stopListening()
        startListening()
    }
    
    private static let eventTapCallback: CGEventTapCallBack = { 
        (proxy: CGEventTapProxy, 
         type: CGEventType, 
         event: CGEvent, 
         userInfo: UnsafeMutableRawPointer?) -> Unmanaged<CGEvent>? in
        
        let manager = Unmanaged<EventTapManager>
            .fromOpaque(userInfo!)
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
        
        // 检查是否是按键重复事件
        if type == .keyDown {
            let isRepeat = event.getIntegerValueField(.keyboardEventAutorepeat) != 0
            if isRepeat {
                // 按键重复，不触发声音
                return Unmanaged.passRetained(event)
            }
        }
        
        let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
        
        // 对于 flagsChanged 事件，需要判断是按下还是释放
        // 通过比较当前和之前的 flags 状态来确定
        if type == .flagsChanged {
            let currentFlags = event.flags
            
            // 检查是否是控制键（cmd、shift、option、control）
            let isCommandKey = currentFlags.contains(.maskCommand) != manager.previousFlags.contains(.maskCommand)
            let isShiftKey = currentFlags.contains(.maskShift) != manager.previousFlags.contains(.maskShift)
            let isOptionKey = currentFlags.contains(.maskAlternate) != manager.previousFlags.contains(.maskAlternate)
            let isControlKey = currentFlags.contains(.maskControl) != manager.previousFlags.contains(.maskControl)
            
            // 处理常规控制键
            // 对于每个控制键，单独判断其状态变化
            if isCommandKey {
                let isKeyDown = currentFlags.contains(.maskCommand)
                manager.keyCallback(CGKeyCode(keyCode), isKeyDown)
            }
            
            if isShiftKey {
                let isKeyDown = currentFlags.contains(.maskShift)
                manager.keyCallback(CGKeyCode(keyCode), isKeyDown)
            }
            
            if isOptionKey {
                let isKeyDown = currentFlags.contains(.maskAlternate)
                manager.keyCallback(CGKeyCode(keyCode), isKeyDown)
            }
            
            if isControlKey {
                let isKeyDown = currentFlags.contains(.maskControl)
                manager.keyCallback(CGKeyCode(keyCode), isKeyDown)
            }
                        
            // 更新之前的 flags 状态
            manager.previousFlags = currentFlags
        } else {
            // 对于 keyDown 和 keyUp 事件，直接传递
            manager.keyCallback(CGKeyCode(keyCode), type == .keyDown)
        }
        
        return Unmanaged.passRetained(event)
    }
}
