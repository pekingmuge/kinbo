//
//  PermissionManager.swift
//  Kinbo
//
//  Created by muge on 2026/4/23.
//

import Foundation
import CoreGraphics
import Combine

class PermissionManager: ObservableObject {
    static let shared = PermissionManager()

    private var checkTimer: Timer?

    @Published private(set) var hasPermission = false

    private init() {}

    func startCheck(interval: TimeInterval = 2.0) {
        checkPermission()
        checkTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            self?.checkPermission()
        }
    }

    func stopCheck() {
        checkTimer?.invalidate()
        checkTimer = nil
    }

    private func checkPermission() {
        let currentPermission = CGPreflightListenEventAccess()

        if currentPermission != hasPermission {
            DispatchQueue.main.async { [weak self] in
                self?.hasPermission = currentPermission
            }
        }
    }
}
