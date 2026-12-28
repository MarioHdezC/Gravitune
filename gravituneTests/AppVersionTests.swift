//
//  AppVersionTests.swift
//  gravituneTests
//
//  Created by Mario Hernández Corral on 29/12/2026.
//

import Testing
@testable import Gravitune

struct AppVersionTests {
    @Test(arguments: [("1.0.0", "1.0.1"), ("1.9.0", "1.10.0"), ("1.9.9", "2.0"), ("1.0", "1.0.1")])
    func ordersVersionsByNumber(older: String, newer: String) throws {
        let older = try #require(AppVersion(older))
        let newer = try #require(AppVersion(newer))
        #expect(older < newer)
        #expect(!(newer < older))
    }

    @Test func ignoresThePrefixAndMissingComponents() {
        #expect(AppVersion("v1.0.0") == AppVersion("1.0"))
    }

    @Test(arguments: ["", "v", "latest", "1..0", "1.0-beta", "-1.0", "1.+2"])
    func rejectsAnythingElse(string: String) {
        #expect(AppVersion(string) == nil)
    }
}
