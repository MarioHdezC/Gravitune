//
//  UpdateViewModelTests.swift
//  gravituneTests
//
//  Created by Mario Hernández Corral on 29/12/2026.
//

import Foundation
import Testing
@testable import Gravitune

/// Serialized because the tests share a defaults suite.
@Suite(.serialized)
struct UpdateViewModelTests {
    private let releases = FakeReleaseProvider()
    private let defaults: UserDefaults

    init() throws {
        let suiteName = "UpdateViewModelTests"
        defaults = try #require(UserDefaults(suiteName: suiteName))
        defaults.removePersistentDomain(forName: suiteName)
    }

    private func makeViewModel() -> UpdateViewModel {
        UpdateViewModel(currentVersion: AppVersion("1.0.0"), releases: releases, defaults: defaults)
    }

    @Test func announcesANewerVersion() async {
        releases.latest = AppVersion("1.1.0")
        let viewModel = makeViewModel()
        await viewModel.check()
        #expect(viewModel.availableVersion == AppVersion("1.1.0"))
    }

    @Test(arguments: ["1.0.0", "0.9.0"])
    func ignoresVersionsThatAreNotNewer(version: String) async {
        releases.latest = AppVersion(version)
        let viewModel = makeViewModel()
        await viewModel.check()
        #expect(viewModel.availableVersion == nil)
    }

    @Test func aFailedCheckKeepsTheNotice() async {
        releases.latest = AppVersion("1.1.0")
        let viewModel = makeViewModel()
        await viewModel.check()
        releases.latest = nil
        await viewModel.check()
        #expect(viewModel.availableVersion == AppVersion("1.1.0"))
    }

    @Test func aDismissedVersionStaysHiddenUntilTheNextOne() async {
        releases.latest = AppVersion("1.1.0")
        let viewModel = makeViewModel()
        await viewModel.check()
        viewModel.dismiss()
        #expect(viewModel.availableVersion == nil)

        let relaunched = makeViewModel()
        await relaunched.check()
        #expect(relaunched.availableVersion == nil)

        releases.latest = AppVersion("1.2.0")
        await relaunched.check()
        #expect(relaunched.availableVersion == AppVersion("1.2.0"))
    }

    @Test func readsTheVersionFromTheGitHubResponse() throws {
        let response = Data(#"{"tag_name": "v1.1.0", "name": "Gravitune 1.1.0"}"#.utf8)
        #expect(try GitHubReleaseClient.version(fromResponse: response) == AppVersion("1.1.0"))
    }

    @Test(arguments: [#"{"message": "API rate limit exceeded"}"#, #"{"tag_name": "nightly"}"#])
    func rejectsUnexpectedResponses(response: String) {
        #expect(throws: (any Error).self) {
            try GitHubReleaseClient.version(fromResponse: Data(response.utf8))
        }
    }
}
