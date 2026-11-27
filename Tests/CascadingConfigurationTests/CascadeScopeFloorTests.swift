//
// CascadeScopeFloorTests.swift
// swift-cascading-configuration
//
// Copyright © 2026 Ross Goldberg
// SPDX-License-Identifier: MIT
//

import CascadingConfiguration
import Testing

struct CascadeScopeFloorTests {
	@available(Configuration 1.0, *)
	@Test
	func `raw value`() {
		#expect(CascadingProvider.CascadeScopeFloor(rawValue: 0) == 0)
		#expect(CascadingProvider.CascadeScopeFloor(rawValue: 1) == 1)
		#expect(CascadingProvider.CascadeScopeFloor(rawValue: -1) == nil)
		#expect(CascadingProvider.CascadeScopeFloor(rawValue: .max) == .noCascading)
		#expect(CascadingProvider.CascadeScopeFloor.noCascading.rawValue == .max)
	}

	@available(Configuration 1.0, *)
	@Test
	func description() {
		#expect((1 as CascadingProvider.CascadeScopeFloor).description == "1")
		#expect(CascadingProvider.CascadeScopeFloor.noCascading.description == "noCascading")
	}

	// Swift Testing has exit tests only on macOS, Linux, FreeBSD, OpenBSD &
	// Windows (e.g., not on Android or iOS)
	#if os(macOS) || os(Linux) || os(FreeBSD) || os(OpenBSD) || os(Windows)
	@available(Configuration 1.0, *)
	@Test
	func `negative literal fails`() async {
		await #expect(processExitsWith: .failure) {
			_ = CascadingProvider.CascadeScopeFloor(integerLiteral: -1)
		}
	}
	#endif
}
