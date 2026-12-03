---
changesette: patch
---

Ranges that match any version, such as `^x`, `x.x`, and `^1.0.0 || *`, are now kept as they are, like `*`, and pinned to the new version only when it is a prerelease. This also applies after `workspace:`, as in `workspace:x`. Until now, some of them were ignored and the others were narrowed to `>=` the new version. A version that cannot be read in full, such as `1.0.0 junk` or `1.0.0-rc!`, in a `package.json` or as the argument of `get-changelog-entry`, is now reported as invalid instead of being cut short.
