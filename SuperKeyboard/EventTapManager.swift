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
    
    init(callback: @escaping KeyEventCallback) {
        self.callback = callback
    }
    
    func startListening() {
        // 创建事件监听，同时监听 keyDown 和 keyUp 事件
        let eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(
                (1 << CGEventType.keyDown.rawValue) | (1 << CGEventType.keyUp.rawValue)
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
        
        guard type == .keyDown || type == .keyUp else {
            return Unmanaged.passRetained(event)
        }
        
        let manager = Unmanaged<EventTapManager>
            .fromOpaque(userInfo!)
            .takeUnretainedValue()
        
        let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
        manager.callback(CGKeyCode(keyCode), type == .keyDown)
        
        return Unmanaged.passRetained(event)
    }
}
