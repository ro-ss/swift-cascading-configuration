//
// CascadingProvider.CascadeContext.swift
// swift-cascading-configuration
//
// Copyright © 2026 Ross Goldberg
// SPDX-License-Identifier: MIT
//

public import Configuration

/// The name of the key context entry that holds a key's cascade scope floor.
///
/// The cascade scope floor is an integer: the minimum number of scopes, not
/// counting the components of its base scope, that a key tried by a cascading
/// lookup keeps. It overrides the cascade scope floor of every upstream
/// provider. An entry whose value is not a nonnegative integer is ignored.
let cascadeScopeFloorContextKey = "cascadingConfiguration.cascadeScopeFloor"

/// The name of the key context entry that holds a key's base scope cascade
/// scope floor.
///
/// The base scope cascade scope floor is an integer: the minimum number of
/// components of its base scope that a key tried by a cascading lookup keeps,
/// if its cascade scope floor is `0`. It overrides the base scope cascade scope
/// floor of every upstream provider whose base scope is not empty. An entry
/// whose value is not a nonnegative integer is ignored.
let baseScopeCascadeScopeFloorContextKey = "cascadingConfiguration.baseScopeCascadeScopeFloor"

/// The prefix of the names of the key context entries that hold a key's base
/// scope.
///
/// A context value cannot be an array, so `baseScope(_:)` stores the base scope
/// as indexed entries (e.g., `cascadingConfiguration.baseScope.count`,
/// `cascadingConfiguration.baseScope.0` &
/// `cascadingConfiguration.baseScope.1`).
let baseScopeContextKeyPrefix = "cascadingConfiguration.baseScope"

@available(Configuration 1.0, *)
extension CascadingProvider {
	/// The entries of a key context that configure a cascade.
	struct CascadeContext {
		/// The cascade scope floor that overrides that of every upstream provider,
		/// if any.
		var cascadeScopeFloor: CascadeScopeFloor?

		/// The base scope cascade scope floor that overrides that of every upstream
		/// provider whose base scope is not empty, if any.
		var baseScopeCascadeScopeFloor: CascadeScopeFloor?

		/// The base scope that overrides that of every upstream provider whose base
		/// scope is not empty, if any; `[]` removes every base scope.
		var baseScope: [String]? // swiftlint:disable:this discouraged_optional_collection
	}

	/// Removes every entry of the cascade context from `context`.
	///
	/// - Parameter context: The key context, which keeps every other entry.
	/// - Returns: The cascade context that `context` held.
	@discardableResult
	static func removeCascadeContext(from context: inout [String: ConfigContextValue]) -> CascadeContext {
		let baseScopePrefix = "\(baseScopeContextKeyPrefix)."
		let baseScopeEntries = context.filter { $0.key.hasPrefix(baseScopePrefix) }
		context = context.filter { !$0.key.hasPrefix(baseScopePrefix) }
		return .init(
			cascadeScopeFloor: .init(contextValue: context.removeValue(forKey: cascadeScopeFloorContextKey)),
			baseScopeCascadeScopeFloor: .init(
				contextValue: context.removeValue(forKey: baseScopeCascadeScopeFloorContextKey),
			),
			baseScope: baseScope(from: baseScopeEntries, prefix: baseScopePrefix),
		)
	}

	/// Returns the base scope that the indexed entries of a key context hold, or
	/// `nil` if they hold none, or if an entry is missing or has a value of
	/// another type.
	///
	/// - Parameters:
	///   - entries: The entries whose names start with `prefix`.
	///   - prefix: The prefix of the names of the entries.
	/// - Returns: The base scope, if any.
	// swiftlint:disable:next discouraged_optional_collection
	private static func baseScope(from entries: [String: ConfigContextValue], prefix: String) -> [String]? {
		// `entries` holds the count & each component, so a count of at least
		// `entries.count` misses a component; `entries` can hold more, because a
		// merge of 2 key contexts (e.g., by `ConfigReader.scoped(to:)`) keeps each
		// component of the older base scope beyond the count of the newer one
		guard case let .int(count) = entries["\(prefix)count"], (0..<entries.count).contains(count) else {
			return nil
		}
		let components = (0..<count)
			.compactMap { index in
				if case let .string(component) = entries["\(prefix)\(index)"] {
					component
				} else {
					nil
				}
			}
		return components.count == count ? components : nil
	}
}

@available(Configuration 1.0, *)
extension CascadingProvider.CascadeScopeFloor {
	/// The floor of a key context value, or `nil` if the value is not a
	/// nonnegative integer.
	init?(contextValue: ConfigContextValue?) {
		guard case let .int(rawValue) = contextValue else {
			return nil
		}
		self.init(rawValue: rawValue)
	}
}

/// The functions that set the cascade context (which only ``CascadingProvider``
/// reads) of a key context.
///
/// Each static function creates a key context that holds only its entries,
/// while each instance method returns a copy of a key context, with its entries
/// replacing any that the context holds, so that calls chain:
///
/// ```swift
/// // Looks up only GIT_A_PAGER in an environment provider whose base scope is ["tool"]
/// let pager = config.string(forKey: .init("a.pager", context: .cascadeScopeFloor(1).baseScope(["git"])))
/// ```
@available(Configuration 1.0, *)
public extension [String: ConfigContextValue] {
	/// Returns a key context whose cascade scope floor overrides that of every
	/// upstream provider of a ``CascadingProvider``.
	///
	/// ```swift
	/// // Tries "a.b.setting", then "a.setting"
	/// let setting = config.string(forKey: .init("a.b.setting", context: .cascadeScopeFloor(1)))
	/// ```
	///
	/// - Parameter floor: The minimum number of scopes, not counting the
	///   components of its base scope, that a key tried by the cascade keeps.
	/// - Returns: A key context that holds only `floor`.
	static func cascadeScopeFloor(_ floor: CascadingProvider.CascadeScopeFloor) -> Self {
		.init().cascadeScopeFloor(floor)
	}

	/// Returns a key context whose base scope cascade scope floor overrides that
	/// of every upstream provider of a ``CascadingProvider`` whose base scope is
	/// not empty.
	///
	/// ```swift
	/// // Tries TOOL_PAGER, then PAGER, in an environment provider whose base scope is ["tool"]
	/// let pager = config.string(forKey: .init("pager", context: .baseScopeCascadeScopeFloor(0)))
	/// ```
	///
	/// - Parameter floor: The minimum number of components of its base scope that
	///   a key tried by the cascade keeps, if its cascade scope floor is `0`.
	/// - Returns: A key context that holds only `floor`.
	static func baseScopeCascadeScopeFloor(_ floor: CascadingProvider.CascadeScopeFloor) -> Self {
		.init().baseScopeCascadeScopeFloor(floor)
	}

	/// Returns a key context whose base scope overrides that of upstream
	/// providers of a ``CascadingProvider``.
	///
	/// An empty base scope removes the base scope of every upstream provider,
	/// while any other base scope replaces each base scope that is not empty:
	///
	/// ```swift
	/// // Looks up only PAGER, even in an environment provider whose base scope is ["tool"]
	/// let pager = config.string(forKey: .init("pager", context: .baseScope([])))
	/// ```
	///
	/// - Parameter baseScope: The base scope of the key.
	/// - Returns: A key context that holds only `baseScope`.
	static func baseScope(_ baseScope: [String]) -> Self {
		.init().baseScope(baseScope)
	}

	/// Returns this key context with a cascade scope floor that overrides that of
	/// every upstream provider of a ``CascadingProvider``.
	///
	/// - Parameter floor: The minimum number of scopes, not counting the
	///   components of its base scope, that a key tried by the cascade keeps.
	/// - Returns: This key context, with `floor` replacing any cascade scope
	///   floor.
	func cascadeScopeFloor(_ floor: CascadingProvider.CascadeScopeFloor) -> Self {
		merging([cascadeScopeFloorContextKey: .int(floor.rawValue)]) { $1 }
	}

	/// Returns this key context with a base scope cascade scope floor that
	/// overrides that of every upstream provider of a ``CascadingProvider`` whose
	/// base scope is not empty.
	///
	/// - Parameter floor: The minimum number of components of its base scope that
	///   a key tried by the cascade keeps, if its cascade scope floor is `0`.
	/// - Returns: This key context, with `floor` replacing any base scope cascade
	///   scope floor.
	func baseScopeCascadeScopeFloor(_ floor: CascadingProvider.CascadeScopeFloor) -> Self {
		merging([baseScopeCascadeScopeFloorContextKey: .int(floor.rawValue)]) { $1 }
	}

	/// Returns this key context with a base scope that overrides that of upstream
	/// providers of a ``CascadingProvider``.
	///
	/// An empty base scope removes the base scope of every upstream provider,
	/// while any other base scope replaces each base scope that is not empty.
	///
	/// - Parameter baseScope: The base scope of the key.
	/// - Returns: This key context, with `baseScope` replacing any base scope.
	func baseScope(_ baseScope: [String]) -> Self {
		let prefix = "\(baseScopeContextKeyPrefix)."
		return baseScope.enumerated()
			.reduce(into: filter { !$0.key.hasPrefix(prefix) }) { context, element in
				context["\(prefix)\(element.offset)"] = .string(element.element)
			}
			.merging(["\(prefix)count": .int(baseScope.count)]) { $1 }
	}
}
