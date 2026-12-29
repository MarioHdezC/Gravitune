//
//  UpdateViewModel.swift
//  gravitune
//
//  Created by Mario Hernández Corral on 29/12/2026.
//

// The App Store delivers its own updates and doesn't allow other mechanisms.
#if !APPSTORE
import Foundation
import Observation

/// Finds out whether there's a newer version than the running one.
@Observable
final class UpdateViewModel {
    // Fixed, so that a network response can never choose where the link leads.
    static let downloadURL = URL(string: "https://github.com/MarioHdezC/gravitune/releases/latest")

    private static let checkInterval: Duration = .seconds(24 * 60 * 60)
    private static let dismissedVersionKey = "dismissedUpdateVersion"

    /// Newer version to announce, or nil if there's none or the user dismissed it.
    private(set) var availableVersion: AppVersion?

    private let currentVersion: AppVersion?
    private let releases: any ReleaseProviding
    private let defaults: UserDefaults

    init(
        currentVersion: AppVersion? = .current,
        releases: any ReleaseProviding = GitHubReleaseClient(),
        defaults: UserDefaults = .standard
    ) {
        self.currentVersion = currentVersion
        self.releases = releases
        self.defaults = defaults
    }

    /// Checks now and once a day until the task is cancelled.
    func run() async {
        while !Task.isCancelled {
            await check()
            try? await Task.sleep(for: Self.checkInterval)
        }
    }

    /// Failures are silent: the next check tries again.
    func check() async {
        guard let currentVersion, let latest = try? await releases.latestVersion() else { return }
        let isNew = latest > currentVersion && latest != dismissedVersion
        availableVersion = isNew ? latest : nil
    }

    /// Hides the notice until there's another version.
    func dismiss() {
        guard let availableVersion else { return }
        defaults.set(availableVersion.description, forKey: Self.dismissedVersionKey)
        self.availableVersion = nil
    }

    private var dismissedVersion: AppVersion? {
        defaults.string(forKey: Self.dismissedVersionKey).flatMap(AppVersion.init)
    }
}
#endif
