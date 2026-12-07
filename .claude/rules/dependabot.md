---
paths:
  - .github/dependabot.yaml
---

# Dependabot

## Rejected Changes

- A Dependabot `cooldown`, because a maintainer can wait to merge a Dependabot
  pull request instead
- Dependabot updates of Swift packages, because nightly CI tests the newest
  release within each version range & `outdated-dependencies.yaml` reports each
  release outside it, while, without `Package.resolved`, Dependabot could only
  propose raising a `from:`, which [Minimum
  Versions](../../CLAUDE.md#minimum-versions) forbids
