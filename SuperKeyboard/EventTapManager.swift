//
//  EventTapManager.swift
//  SuperKeyboard
//
//  Created by muge on 2026/4/15.
//

import Cocoa
import Carbon

class EventTapManager {
    
    typealias KeyEventCallback = (CGKeyCode, Bool) -> Void // Bool 表示是否为 keyDown 事件
    
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private let callback: KeyEventCallback
    private var previousFlags: CGEventFlags = [] // 用于跟踪之前的 flags 状态
    
    init(callback: @escaping KeyEventCallback) {
        self.callback = callback
    }
    
    func startListening() {
        // 创建事件监听，同时监听 keyDown、keyUp 和 flagsChanged 事件
        let eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(
                (1 << CGEventType.keyDown.rawValue) | (1 << CGEventType.keyUp.rawValue) | (1 << CGEventType.flagsChanged.rawValue)
            ),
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
    }
    
    func stopListening() {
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
    }
    
    private static let eventTapCallback: CGEventTapCallBack = { 
        (proxy: CGEventTapProxy, 
         type: CGEventType, 
         event: CGEvent, 
         userInfo: UnsafeMutableRawPointer?) -> Unmanaged<CGEvent>? in
        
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
        
        let manager = Unmanaged<EventTapManager>
            .fromOpaque(userInfo!)
            .takeUnretainedValue()
        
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
                manager.callback(CGKeyCode(keyCode), isKeyDown)
            }
            
            if isShiftKey {
                let isKeyDown = currentFlags.contains(.maskShift)
                manager.callback(CGKeyCode(keyCode), isKeyDown)
            }
            
            if isOptionKey {
                let isKeyDown = currentFlags.contains(.maskAlternate)
                manager.callback(CGKeyCode(keyCode), isKeyDown)
            }
            
            if isControlKey {
                let isKeyDown = currentFlags.contains(.maskControl)
                manager.callback(CGKeyCode(keyCode), isKeyDown)
            }
                        
            // 更新之前的 flags 状态
            manager.previousFlags = currentFlags
        } else {
            // 对于 keyDown 和 keyUp 事件，直接传递
            manager.callback(CGKeyCode(keyCode), type == .keyDown)
        }
        
        return Unmanaged.passRetained(event)
    }
}
