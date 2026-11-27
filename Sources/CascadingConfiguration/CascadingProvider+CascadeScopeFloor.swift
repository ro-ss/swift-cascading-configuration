//
// CascadingProvider+CascadeScopeFloor.swift
// swift-cascading-configuration
//
// Copyright © 2026 Ross Goldberg
// SPDX-License-Identifier: MIT
//

import Configuration

@available(Configuration 1.0, *)
public extension CascadingProvider {
	/// A minimum number of leading scopes that a cascade keeps (e.g., `1`): a
	/// cascade scope floor does not count the components of a base scope, while a
	/// base scope cascade scope floor counts only them. `0` keeps none of the
	/// scopes that the floor counts, while ``noCascading`` keeps every one.
	struct CascadeScopeFloor: Hashable, Sendable {
		/// The floor that keeps every scope that it counts, because no key has as
		/// many scopes.
		public static let noCascading = Self(validRawValue: .max)

		/// The minimum number of leading scopes that a cascade keeps.
		public let rawValue: Int

		/// The floor of a key context value, or `nil` if the value is not a
		/// nonnegative integer.
		init?(contextValue: ConfigContextValue?) {
			guard case let .int(rawValue) = contextValue else {
				return nil
			}
			self.init(rawValue: rawValue)
		}

		private init(validRawValue: Int) {
			rawValue = validRawValue
		}
	}
}

@available(Configuration 1.0, *)
extension CascadingProvider.CascadeScopeFloor: RawRepresentable {
	/// Creates the floor of `rawValue`, or `nil` if `rawValue` is negative, for
	/// an `Int` that is known only at run time.
	public init?(rawValue: Int) {
		guard rawValue >= 0 else {
			return nil
		}
		self.init(validRawValue: rawValue)
	}
}

@available(Configuration 1.0, *)
extension CascadingProvider.CascadeScopeFloor: ExpressibleByIntegerLiteral {
	/// Creates the floor of `value` (e.g., `1`).
	///
	/// - Precondition: `value` is not negative.
	public init(integerLiteral value: Int) {
		precondition(value >= 0, "A cascade scope floor cannot be negative: \(value)")
		self.init(validRawValue: value)
	}
}

@available(Configuration 1.0, *)
extension CascadingProvider.CascadeScopeFloor: CustomStringConvertible {
	/// The raw value of the floor (e.g., `1`), or `noCascading` for
	/// ``noCascading``.
	public var description: String {
		self == .noCascading ? "noCascading" : "\(rawValue)"
	}
}
