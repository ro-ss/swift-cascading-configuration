---
paths:
  - .github/workflows/**
  - Brewfile
  - Scripts/**
---

# Scripting

- Use zsh for scripts (except for shell-specific completion scripts), compatible
  with the zsh version ([currently 5.9](https://opensource.apple.com/releases/))
  bundled with the oldest macOS major version supported by
  `CascadingConfiguration` ([currently 15](../../Package.swift)) & all later
  ones
- Use a `#!/bin/zsh -f` shebang (changing options as necessary)
- Start each development script with `. "${0:A:h}/_setup-script"`, overriding
  its zsh settings as necessary
- Print each error of a development script itself (not each finding that it
  reports at a file location, e.g., a lint violation) via `print_error` & each
  heading of a section of its output via `print_section`, never directly
- Prefer concision to verbosity
- If performance is at least almost equivalent or better, prefer in descending
  order:
  - zsh expansions
  - zsh globs
  - zsh builtins
  - zsh loops
  - external commands
- Make variables local & readonly when possible
- Use `cp -c` instead of `cp`
- Use `trash` instead of `rm`, except to free disk space on a Linux runner,
  which has no `trash`
- In a GHA job that runs on any x86_64 runner, never use Homebrew (e.g., via
  `Scripts/bootstrap`), which no longer bottles updated formulae for x86_64, so
  upgrading builds them from source; install only the tools that the job needs,
  from their vendors' releases (e.g., Swiftly's `swiftly.pkg` from swift.org)

## Releases

- Never delete a valid public version tag (one with a trusted SSH signature that
  is on `main`, as `tag-pushed.yaml` checks); `release-cancel` retains local
  version tags, too

## Rejected Changes

- A check that each tool version that a `Brewfile` comment records matches the
  installed version, because each records only the latest version known to work,
  which a newer version need not break
- A `timeout-minutes` for a workflow job, because a maintainer starts each rare
  run & can cancel it
- Pinning a tool that nightly CI runs (e.g., a Homebrew formula, Swiftly, or a
  Swift container's patch version) to an exact version, because running the
  latest one reveals each breaking release promptly; only what Dependabot
  updates (e.g., an action) is pinned
- Installing Swiftly via Homebrew in CI, because the unversioned `swiftly.pkg`
  is already the latest one, needs no build & needs no Homebrew on an x86_64
  runner
- Testing Swift 6.3 on fewer macOS runners, because dropping its 3 jobs that do
  not run on `macos-26` would save only about 5 minutes per run
