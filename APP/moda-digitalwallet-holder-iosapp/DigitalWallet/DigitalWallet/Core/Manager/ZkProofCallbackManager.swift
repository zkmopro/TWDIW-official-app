//
//  ZkProofCallbackManager.swift
//  DigitalWallet
//

import Foundation

/// Bridges the zkID (OpenAC) proof deep-link callback to Swift Concurrency callers.
/// Usage:
///   1. Caller awaits `waitForProof()` — suspends until proof arrives.
///   2. SceneDelegate calls `receiveProof(_:)` when modadigitalwallet://zkproof-result arrives.
@MainActor
final class ZkProofCallbackManager {
    static let shared = ZkProofCallbackManager()

    private var continuation: CheckedContinuation<String, Never>?

    private init() {}

    /// Suspends the caller until zkID sends back a proof via deep link.
    func waitForProof() async -> String {
        await withCheckedContinuation { cont in
            continuation = cont
        }
    }

    /// Called on the main thread by SceneDelegate when the proof URL arrives.
    func receiveProof(_ base64Proof: String) {
        continuation?.resume(returning: base64Proof)
        continuation = nil
    }
}
