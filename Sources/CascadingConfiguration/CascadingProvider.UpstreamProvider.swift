//
// CascadingProvider.UpstreamProvider.swift
// swift-cascading-configuration
//
// Copyright © 2026 Ross Goldberg
// SPDX-License-Identifier: MIT
//

public import Configuration

@available(Configuration 1.0, *)
public extension CascadingProvider {
	/// An upstream provider of a cascading provider, with its own base scope &
	/// floors.
	struct UpstreamProvider: Sendable {
		/// The provider to query, which cannot be a ``CascadingProvider``.
		public let provider: any ConfigProvider

		/// The scopes that are prepended to every key that the provider is asked
		/// for (e.g., `["tool"]`), unless the key's context overrides them.
		public var baseScope: [String]

		/// The minimum number of scopes, not counting the components of its base
		/// scope, that a key tried by the cascade keeps, unless the key's context
		/// overrides it.
		public var cascadeScopeFloor: CascadeScopeFloor

		/// The minimum number of components of its base scope that a key tried by
		/// the cascade keeps, if the base scope is not empty & the cascade scope
		/// floor is `0`, unless the key's context overrides it.
		public var baseScopeCascadeScopeFloor: CascadeScopeFloor

		/// Creates an upstream provider.
		///
		/// - Parameters:
		///   - provider: The provider to query.
		///   - baseScope: The scopes that are prepended to every key that
		///     `provider` is asked for.
		///   - cascadeScopeFloor: The minimum number of scopes, not counting the
		///     components of its base scope, that a key tried by the cascade keeps.
		///   - baseScopeCascadeScopeFloor: The minimum number of components of its
		///     base scope that a key tried by the cascade keeps, if `baseScope` is
		///     not empty & the cascade scope floor is `0`;
		///     ``CascadeScopeFloor/noCascading`` keeps the whole base scope.
		/// - Precondition: `provider` is not a ``CascadingProvider``, whose own
		///   upstream providers can be listed instead.
		public init(
			_ provider: some ConfigProvider,
			baseScope: [String] = [],
			cascadeScopeFloor: CascadeScopeFloor = 0,
			baseScopeCascadeScopeFloor: CascadeScopeFloor = .noCascading,
		) {
			precondition(
				!(provider is CascadingProvider),
				"An upstream provider cannot be a CascadingProvider, whose own upstream providers can be listed instead",
			)
			self.provider = provider
			self.baseScope = baseScope
			self.cascadeScopeFloor = cascadeScopeFloor
			self.baseScopeCascadeScopeFloor = baseScopeCascadeScopeFloor
		}

		/// Always fails a precondition, because an upstream provider cannot be a
		/// ``CascadingProvider``, whose own upstream providers can be listed
		/// instead; this initializer is deprecated, so that each call to it warns
		/// at compile time.
		///
		/// - Parameters:
		///   - provider: The provider to query.
		///   - baseScope: The scopes that are prepended to every key that
		///     `provider` is asked for.
		///   - cascadeScopeFloor: The minimum number of scopes, not counting the
		///     components of its base scope, that a key tried by the cascade keeps.
		///   - baseScopeCascadeScopeFloor: The minimum number of components of its
		///     base scope that a key tried by the cascade keeps, if `baseScope` is
		///     not empty & the cascade scope floor is `0`;
		///     ``CascadeScopeFloor/noCascading`` keeps the whole base scope.
		@available(
			*,
			deprecated,
			message: "An upstream provider cannot be a CascadingProvider, whose own upstream providers can be listed instead"
		)
		public init(
			_ provider: CascadingProvider,
			baseScope: [String] = [],
			cascadeScopeFloor: CascadeScopeFloor = 0,
			baseScopeCascadeScopeFloor: CascadeScopeFloor = .noCascading,
		) {
			// An explicit type, unlike `as any ConfigProvider`, lets the call open
			// the existential, so that it calls the generic initializer, which fails
			// its precondition, not this one
			let provider: any ConfigProvider = provider
			self.init(
				provider,
				baseScope: baseScope,
				cascadeScopeFloor: cascadeScopeFloor,
				baseScopeCascadeScopeFloor: baseScopeCascadeScopeFloor,
			)
		}
	}
}

@available(Configuration 1.0, *)
extension CascadingProvider.UpstreamProvider: CustomStringConvertible {
	/// The description of the provider, the base scope & the floors, e.g.:
	///
	/// ```text
	/// UpstreamProvider[provider: …, baseScope: ["tool"], cascadeScopeFloor: 0, baseScopeCascadeScopeFloor: noCascading]
	/// ```
	public var description: String {
		description(withProvider: .init(describing: provider))
	}
}

@available(Configuration 1.0, *)
extension CascadingProvider.UpstreamProvider: CustomDebugStringConvertible {
	/// The debug description of the provider, the base scope & the floors.
	public var debugDescription: String {
		description(withProvider: .init(reflecting: provider))
	}
}

@available(Configuration 1.0, *)
private extension CascadingProvider.UpstreamProvider {
	/// Returns the description of this upstream provider, whose provider has the
	/// description `providerDescription`.
	func description(withProvider providerDescription: String) -> String {
		"""
		UpstreamProvider[provider: \(providerDescription), baseScope: \(baseScope), \
		cascadeScopeFloor: \(cascadeScopeFloor), baseScopeCascadeScopeFloor: \(baseScopeCascadeScopeFloor)]
		"""
	}
}
