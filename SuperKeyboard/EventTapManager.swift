//
//  EventTapManager.swift
//  SuperKeyboard
//
//  Created by muge on 2026/4/15.
//

import Cocoa
import Carbon

class EventTapManager {
    
    typealias KeyDownCallback = (CGKeyCode) -> Void
    
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private let callback: KeyDownCallback
    
    init(callback: @escaping KeyDownCallback) {
        self.callback = callback
    }
    
    func startListening() {
        // 创建事件监听
        let eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(
                1 << CGEventType.keyDown.rawValue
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
        
        guard type == .keyDown else {
            return Unmanaged.passRetained(event)
        }
        
        let manager = Unmanaged<EventTapManager>
            .fromOpaque(userInfo!)
            .takeUnretainedValue()
        
        let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
        manager.callback(CGKeyCode(keyCode))
        
        return Unmanaged.passRetained(event)
    }
}
