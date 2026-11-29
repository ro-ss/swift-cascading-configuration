//
// CascadeContextTests.swift
// swift-cascading-configuration
//
// Copyright © 2026 Ross Goldberg
// SPDX-License-Identifier: MIT
//

import CascadingConfiguration
import Testing

struct CascadeContextTests {
	@available(Configuration 1.0, *)
	@Test
	func `cascade scope floor entries`() {
		#expect([String: ConfigContextValue].cascadeScopeFloor(1) == ["cascadingConfiguration.cascadeScopeFloor": 1])
		#expect(
			[String: ConfigContextValue].cascadeScopeFloor(.noCascading)
				== ["cascadingConfiguration.cascadeScopeFloor": .int(.max)],
		)
	}

	@available(Configuration 1.0, *)
	@Test
	func `base scope cascade scope floor entries`() {
		#expect(
			[String: ConfigContextValue].baseScopeCascadeScopeFloor(0)
				== ["cascadingConfiguration.baseScopeCascadeScopeFloor": 0],
		)
	}

	@available(Configuration 1.0, *)
	@Test
	func `base scope entries`() {
		#expect([String: ConfigContextValue].baseScope([]) == ["cascadingConfiguration.baseScope.count": 0])
		#expect(
			[String: ConfigContextValue].baseScope(["org", "tool"])
				== [
					"cascadingConfiguration.baseScope.count": 2,
					"cascadingConfiguration.baseScope.0": "org",
					"cascadingConfiguration.baseScope.1": "tool",
				],
		)
	}

	@available(Configuration 1.0, *)
	@Test
	func `entries replace their own kind only`() {
		#expect(
			["environment": "production", "cascadingConfiguration.baseScopeCount": "kept"]
				.cascadeScopeFloor(2)
				.baseScopeCascadeScopeFloor(1)
				.baseScope(["org", "tool"])
				.cascadeScopeFloor(1)
				.baseScopeCascadeScopeFloor(0)
				// Leaves no entry of the replaced base scope
				.baseScope(["git"])
				== [
					"environment": "production",
					"cascadingConfiguration.baseScopeCount": "kept",
					"cascadingConfiguration.cascadeScopeFloor": 1,
					"cascadingConfiguration.baseScopeCascadeScopeFloor": 0,
					"cascadingConfiguration.baseScope.count": 1,
					"cascadingConfiguration.baseScope.0": "git",
				],
		)
	}

	@available(Configuration 1.0, *)
	@Test
	func `cascade context removed from upstream context`() throws {
		let upstream = KeyRecordingProvider()
		let key = AbsoluteConfigKey(
			["a", "setting"],
			context: [
				"environment": "production",
				// Not in the cascade context, despite sharing its name with the base
				// scope entries
				"baseScope.0": "kept",
			]
				.baseScope(["tool"])
				.cascadeScopeFloor(1)
				.baseScopeCascadeScopeFloor(0),
		)
		_ = try CascadingProvider(providers: .init(upstream)).value(forKey: key, type: .string)
		#expect(upstream.contexts == [["baseScope.0": "kept", "environment": "production"]])
	}

	@available(Configuration 1.0, *)
	@Test(arguments: [ConfigContextValue.string("0"), -1])
	func `cascade scope floor ignored unless nonnegative integer`(floor: ConfigContextValue) throws {
		// The entry would let the cascade reach "setting" if it were not ignored
		let recorder = KeyRecordingProvider()
		_ = try CascadingProvider(providers: .init(recorder, cascadeScopeFloor: 1)).value(
			forKey: .init(["a", "setting"], context: ["cascadingConfiguration.cascadeScopeFloor": floor]),
			type: .string,
		)
		#expect(recorder.keys == ["a.setting"])
		#expect(recorder.contexts == [[:]])
	}

	@available(Configuration 1.0, *)
	@Test(arguments: [ConfigContextValue.string("0"), -1])
	func `base scope cascade scope floor ignored unless nonnegative integer`(floor: ConfigContextValue) throws {
		// The entry would let the cascade remove the base scope if it were not
		// ignored
		let recorder = KeyRecordingProvider()
		_ = try CascadingProvider(providers: .init(recorder, baseScope: ["tool"])).value(
			forKey: .init(["install", "limit"], context: ["cascadingConfiguration.baseScopeCascadeScopeFloor": floor]),
			type: .string,
		)
		#expect(recorder.keys == ["tool.install.limit", "tool.limit"])
		#expect(recorder.contexts == [[:], [:]])
	}

	@available(Configuration 1.0, *)
	@Test(
		arguments: [
			// The base scope claims 2 components, but has only 1
			[
				"cascadingConfiguration.baseScope.count": ConfigContextValue.int(2),
				"cascadingConfiguration.baseScope.0": "git",
			],
			// The base scope claims more components than any context can hold
			["cascadingConfiguration.baseScope.count": .int(.max)],
			// The base scope claims a negative number of components
			["cascadingConfiguration.baseScope.count": -1],
			// A component of the base scope is not a string
			["cascadingConfiguration.baseScope.count": 1, "cascadingConfiguration.baseScope.0": 1],
			// The base scope has a component, but no count
			["cascadingConfiguration.baseScope.0": "git"],
			// The count of the base scope is not an integer
			["cascadingConfiguration.baseScope.count": "1", "cascadingConfiguration.baseScope.0": "git"],
			// The base scope has as many components as it claims, but lacks the
			// component at index 1
			[
				"cascadingConfiguration.baseScope.count": 2,
				"cascadingConfiguration.baseScope.0": "org",
				"cascadingConfiguration.baseScope.2": "git",
			],
		],
	)
	func `invalid base scope context is ignored`(context: [String: ConfigContextValue]) throws {
		let recorder = KeyRecordingProvider()
		let provider = CascadingProvider(providers: .init(recorder, baseScope: ["tool"]))
		_ = try provider.value(forKey: .init(["pager"], context: context), type: .string)
		#expect(recorder.keys == ["tool.pager"])
		#expect(recorder.contexts == [[:]])
	}

	@available(Configuration 1.0, *)
	@Test(
		arguments: [
			// The merged context holds the component of index 1 of the reader's base
			// scope beyond the count of the key's base scope
			(["org", "tool"], ["git"], ["git.x.pager", "git.pager"]),
			(["org"], [], ["x.pager", "pager"]),
		],
	)
	func `base scope context of key overrides that of scoped reader`(
		readerBaseScope: [String],
		keyBaseScope: [String],
		expected: [String],
	) {
		let recorder = KeyRecordingProvider()
		_ = ConfigReader(provider: CascadingProvider(providers: .init(recorder, baseScope: ["tool"])))
			.scoped(to: .init("x", context: .baseScope(readerBaseScope)))
			.string(forKey: .init("pager", context: .baseScope(keyBaseScope)))
		#expect(recorder.keys == expected)
	}
}
