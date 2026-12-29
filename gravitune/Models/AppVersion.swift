//
//  AppVersion.swift
//  gravitune
//
//  Created by Mario Hernández Corral on 29/12/2026.
//

// The App Store delivers its own updates and doesn't allow other mechanisms.
#if !APPSTORE
import Foundation

/// A version made of numbers separated by dots, such as 1.2.0.
nonisolated struct AppVersion: Sendable {
    private let components: [Int]

    /// Accepts an optional "v" prefix, as in the release tags. Returns nil for anything else.
    init?(_ string: String) {
        let number = string.hasPrefix("v") ? string.dropFirst() : Substring(string)
        let parts = number.split(separator: ".", omittingEmptySubsequences: false)
        let components = parts.compactMap { part in
            part.allSatisfy { $0.isASCII && $0.isNumber } ? Int(part) : nil
        }
        guard components.count == parts.count else { return nil }
        self.components = components
    }

    /// Version of the running app.
    static var current: AppVersion? {
        let value = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        return value.flatMap(AppVersion.init)
    }

    /// Missing components count as zero, so 1.0 and 1.0.0 are the same version.
    private func component(at index: Int) -> Int {
        index < components.count ? components[index] : 0
    }
}

nonisolated extension AppVersion: Comparable {
    static func == (lhs: AppVersion, rhs: AppVersion) -> Bool {
        !(lhs < rhs) && !(rhs < lhs)
    }

    static func < (lhs: AppVersion, rhs: AppVersion) -> Bool {
        for index in 0..<max(lhs.components.count, rhs.components.count) {
            let (left, right) = (lhs.component(at: index), rhs.component(at: index))
            if left != right { return left < right }
        }
        return false
    }
}

nonisolated extension AppVersion: CustomStringConvertible {
    var description: String {
        components.map(String.init).joined(separator: ".")
    }
}
#endif
