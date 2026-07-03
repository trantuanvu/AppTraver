//
//  AuthFlowLock.swift
//  Eluxia
//
//  Created by admin on 11/1/26.
//

import Foundation

actor AuthFlowLock {
    static let shared = AuthFlowLock()
    private var isRunning = false

    func run(_ block: @escaping () async throws -> Void) async throws {
        while isRunning {
            try await Task.sleep(nanoseconds: 100_000_000) // 0.1s
        }
        isRunning = true
        defer { isRunning = false }
        try await block()
    }
}
