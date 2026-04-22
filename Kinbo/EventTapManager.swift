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
            return false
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
        isListening = true
        return true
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
        
        let manager = Unmanaged<EventTapManager>
            .fromOpaque(userInfo!)
            .takeUnretainedValue()
        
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
                        
            manager.previousFlags = currentFlags
        } else {
            manager.keyCallback(CGKeyCode(keyCode), type == .keyDown)
        }
        
        return Unmanaged.passRetained(event)
    }
}