# Rejected Changes

Each item is a change that was rejected, with its reason.

- Building the keys of a cascading lookup lazily, which needs more than a
  `.lazy`, because the gain (skipping the keys after the 1st that finds a value)
  does not yet justify the complexity
- A Dependabot `cooldown`, because a maintainer can wait to merge a Dependabot
  pull request instead
- A check that each tool version that a `Brewfile` comment records matches the
  installed version, because each records only the latest version known to work,
  which a newer version need not break
- A `timeout-minutes` for a workflow job, because a maintainer starts each rare
  run & can cancel it
- Dependabot updates of Swift packages, because nightly CI tests the newest
  release within each version range & `outdated-dependencies.yaml` reports each
  release outside it, while, without `Package.resolved`, Dependabot could only
  propose raising a `from:`, which [Minimum
  Versions](../../CLAUDE.md#minimum-versions) forbids
- Pinning a tool that nightly CI runs (e.g., a Homebrew formula, Swiftly, or a
  Swift container's patch version) to an exact version, because running the
  latest one reveals each breaking release promptly; only what Dependabot
  updates (e.g., an action) is pinned
- Installing Swiftly via Homebrew in CI, because the unversioned `swiftly.pkg`
  is already the latest one, needs no build & needs no Homebrew on an x86_64
  runner
- Testing Swift 6.3 on fewer macOS runners, because dropping its 3 jobs that do
  not run on `macos-26` would save only about 5 minutes per run
- Rejecting a `passingCascadeContext()` wrapper of a `CascadingProvider` as an
  upstream provider, as `CascadingProvider.Upstream` rejects a bare
  `CascadingProvider`, because the DocC of `CascadingProvider` already says to
  avoid an upstream provider that wraps one & no check can detect every other
  kind of wrapper
