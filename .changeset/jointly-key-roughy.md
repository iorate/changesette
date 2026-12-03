---
changesette: patch
---

Wildcard ranges that npm reads as `*`, such as `^x`, `~*`, and `^1.0.0 || *`, are now handled like `*` instead of being ignored. A range ending in a wildcard, such as `1.0.0 - x`, is now managed as well. A `version` followed by extra characters, such as `1.0.0 junk`, is now reported as invalid instead of being read as `1.0.0`.
