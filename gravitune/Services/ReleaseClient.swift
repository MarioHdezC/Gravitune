//
//  ReleaseClient.swift
//  gravitune
//
//  Created by Mario Hernández Corral on 29/12/2026.
//

// The App Store delivers its own updates and doesn't allow other mechanisms.
#if !APPSTORE
import Foundation

protocol ReleaseProviding {
    func latestVersion() async throws -> AppVersion
}

/// Reads the latest published release from GitHub, which excludes drafts and prereleases.
struct GitHubReleaseClient: ReleaseProviding {
    private static let latestReleaseURL = URL(
        string: "https://api.github.com/repos/MarioHdezC/gravitune/releases/latest"
    )

    private struct Release: Decodable {
        let tagName: String

        enum CodingKeys: String, CodingKey {
            case tagName = "tag_name"
        }
    }

    // Ephemeral, so it leaves no cookies or cache on disk.
    private let session = URLSession(configuration: .ephemeral)

    func latestVersion() async throws -> AppVersion {
        guard let url = Self.latestReleaseURL else { throw URLError(.badURL) }
        let (data, _) = try await session.data(from: url)
        return try Self.version(fromResponse: data)
    }

    static func version(fromResponse data: Data) throws -> AppVersion {
        let release = try JSONDecoder().decode(Release.self, from: data)
        guard let version = AppVersion(release.tagName) else { throw URLError(.cannotParseResponse) }
        return version
    }
}
#endif
