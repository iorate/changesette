# changesette

## 7.5.5

### Patch Changes

- Fix `changesette version` failing to update `package.json` files that start with a UTF-8 BOM.

## 7.5.4

### Patch Changes

- The Linux binaries now require `libgcc_s.so.1` at run time, which mainstream distributions install by default.

- The macOS binaries are now stripped of symbols, which makes them smaller.

## 7.5.3

### Patch Changes

- The setup action now also verifies that the archive was attested by a release run on the `main` branch.

## 7.5.2

### Patch Changes

- The setup action now retries a download that fails with a transient error. It now installs the binary into the runner's temporary directory instead of the tool cache, so every run of the action downloads the archive and verifies its build provenance.

## 7.5.1

### Patch Changes

- changesette can now be installed with Scoop from the bucket `iorate/scoop-bucket`.

## 7.5.0

### Minor Changes

- Remove the shell and PowerShell installers and the checksum files from the releases. The release archives are now named `changesette-v<version>-<target>.tar.gz` (`.zip` on Windows) with the binary at the root of the archive, their attestations are signed by `.github/workflows/release.yml`, and releases are tagged `v<version>` only.

- The npm package `@iorate/changesette` now gets the binary from an optional dependency for the platform (`@iorate/changesette-<os>-<arch>`) instead of downloading it from the GitHub release when it is installed. It no longer has an install script, so it also works where package managers do not run them.

### Patch Changes

- The Linux binaries now run on glibc 2.28 and later.

## 7.4.1

### Patch Changes

- Fix the setup action failing with `unzip: command not found` on Windows runners whose Git for Windows does not include `unzip`.

## 7.4.0

### Minor Changes

- Add `--allow-no-changes` to `version` as the new name of `--allow-no-changesets`, as changesets 3.2 does. The old name keeps working.

## 7.3.1

### Patch Changes

- Ranges that match any version, such as `^x`, `x.x`, and `^1.0.0 || *`, are now kept as they are, like `*`, and pinned to the new version only when it is a prerelease. This also applies after `workspace:`, as in `workspace:x`. Until now, some of them were ignored and the others were narrowed to `>=` the new version. A version that cannot be read in full, such as `1.0.0 junk` or `1.0.0-rc!`, in a `package.json` or as the argument of `get-changelog-entry`, is now reported as invalid instead of being cut short.

## 7.3.0

### Minor Changes

- Read the `_` key in a changeset's front matter as metadata instead of a package name, as changesets 3.1 does. `status --output` and `version --output` report it as `metadata` on each changeset, and `set-summary` keeps it. The value must be a mapping that has a JSON form.

## 7.2.2

### Patch Changes

- `version --output` no longer suppresses the report of bumped packages and updated dependencies on stderr.

## 7.2.1

### Patch Changes

- Duplicate keys in a changeset's frontmatter, `pnpm-workspace.yaml`, or `.yarnrc.yml` are now reported as invalid YAML instead of silently keeping the last value, as changesets and pnpm do.

## 7.2.0

### Minor Changes

- Support the `catalog:` protocol of pnpm, yarn, and bun: a catalog reference is resolved through the workspace's catalogs, and a catalog entry that points at a released workspace package is rewritten in place.

## 7.1.0

### Minor Changes

- Fail `version` and `status` when a released package depends, directly or through unreleased packages, on a skipped package that has unreleased changes, unless `--allow-unreleased-dependencies` is given.

## 7.0.1

### Patch Changes

- `get-changelog-entry` prints a section of a CHANGELOG.md with CRLF line endings as LF, instead of carrying `\r` into the output.

## 7.0.0

### Major Changes

- `version` now manages the dependencies between the packages of a workspace, as changesets does:

  - A package whose `dependencies`, `peerDependencies`, or `optionalDependencies` range no longer includes the new version of another package is bumped as a patch, transitively.
  - Every internal dependency range on a released package, in released and unreleased packages alike, is raised to the new version: `^1.0.0` becomes `^1.0.1`, `>=1.0.0 <2.0.0` becomes `>=1.0.1 <2.0.0`, and a range the new version leaves keeps its shape, as in `^2.0.0`. `workspace:*`, `workspace:^`, and `workspace:~` are left as they are, and a snapshot release pins the snapshot version. A package rewritten this way without being released appears in the release plan as a release of type `none`.
  - A released package lists the new versions of the released packages in its `dependencies` and `peerDependencies` under `- Updated dependencies` in `### Patch Changes` of its changelog (a `workspace:` range counts even when it is left as it is; a range `updateInternalDependencies` leaves alone does not), and `status --verbose` lists them as well.
  - `updateInternalDependencies` and `bumpVersionsWithWorkspaceProtocolOnly` in `.changeset/config.json` are honored, and `init` writes them with their defaults. `changesette.manageInternalDependencies: false` restores the previous behavior.
  - Every release in the release plan carries `dir`, the package directory relative to the workspace root, and `name`, `oldVersion`, and `newVersion` are omitted for a package without them.
  - The workspace now includes every package it lists, the root and packages without a `name` or `version` included. A package without a `name` or `version` is skipped like an ignored or private one: it is never versioned, `get-packages --all` lists it without the missing fields, and a changeset naming only skipped packages is left in place. When several packages share a name, the name resolves to the last of them in directory order, and the others are skipped as well; such a package is reported with a warning unless it is skipped for another reason.
  - Versions are now read as npm reads them: `v1.0.0` and `01.0.0` are accepted as `1.0.0`, and so is `1.0.0 garbage`, whereas a component larger than JavaScript's `Number.MAX_SAFE_INTEGER` is rejected.

### Patch Changes

- When `package.json` repeats a key, `version` now rewrites the last occurrence, the one Node.js reads, instead of the first.

- The setup action no longer runs the downloaded binary to compare its `--version` output with the expected version, since the version is already fixed by the release tag and the build provenance.

- A changeset with CRLF line endings is read as if it used LF, so its summary no longer carries `\r` into the release plan and the status output. `version` now writes a new changelog section with the line ending of the existing CHANGELOG.md, instead of LF with an extra blank line after the title when the file uses CRLF.

## 6.4.1

### Patch Changes

- Always pretty-print the JSON output of `get-packages` and `version --output -`, instead of printing it on a single line when stdout is not a terminal.

- Warn when no workspace is found at the root, and drop the implementation details from the `--root` help text.

## 6.4.0

### Minor Changes

- A directory without a `package.json` is now a workspace root with no members instead of an error, so `init` can run before the `package.json` exists. Such a directory becomes the root when `--root` names it, or when it is the working directory and no `package.json`, `pnpm-workspace.yaml`, or `yarn.lock` is found in it or any parent.

- **Semi-breaking:** the root package is now always a workspace member candidate under npm, as it already was under Yarn and pnpm, so an npm root whose `package.json` has a `name` and a valid `version` becomes a member, and no negative pattern excludes it; a private root is still skipped unless `privatePackages.version` is set, and `ignore` excludes it.

### Patch Changes

- Ignore an invalid "workspaces" field in package.json or an invalid pnpm-workspace.yaml with a warning instead of failing. Under Yarn, a "workspaces" array containing a non-string is now ignored as a whole instead of having the non-string skipped.

## 6.3.1

### Patch Changes

- The setup action now verifies that the installed binary reports the expected version.

## 6.3.0

### Minor Changes

- **Semi-breaking:** workspace discovery now follows each package manager more closely, so the workspace root and the members found for an existing repository can differ from those of the previous release.

  - A `yarn.lock` marks a Yarn workspace root. The nearest `pnpm-workspace.yaml` or `yarn.lock` above the working directory is the root (within one directory the former wins). Without either, npm's own rule applies: the nearest `package.json` is the root unless the `workspaces` of an ancestor lists it as a member, in which case that ancestor is. So a `workspaces` field below one of those markers, such as in a Yarn worktree child or a leftover `{"nohoist": [...]}` in a pnpm member, no longer becomes a root of its own; a leftover `workspaces` in an npm member no longer does either, as npm re-roots to the workspace root; and a package the npm root above does not list, such as an example, is a single package, as it is for npm.
  - While looking for an npm workspace root, a `package.json` above the nearest one that fails to parse is passed over with a warning, as npm reads it as `{}`; the nearest one still has to parse unless `changesette.packages` replaces the enumeration.
  - A falsy `workspaces` field (`false`, `0`, `""`) is now passed over like `null`.
  - Under Yarn, a `workspaces` field that is neither an array nor `{"packages": [...]}` is ignored with a warning, and a non-string pattern in it is skipped with a warning, as Yarn ignores both; under npm they remain errors, as npm rejects them.
  - The Yarn root package is always a member candidate, and the `workspaces` field of every Yarn member is expanded in turn, as Yarn does for its worktrees.
  - An empty pattern matches nothing instead of being an error, and a `/` inside a character class is accepted as a class member. A leading Windows drive prefix is no longer an error: `C:/x` is read like `C:\x` and `C:*`, with `C:` compared with the directory entries as a name, so it silently matches nothing. A `\` remains an escape in every dialect; npm's rewriting of `\` to `/` is not reproduced.
  - A literal segment is now compared with the directory entries like a wildcard, so on a case-insensitive filesystem an all-literal pattern such as `A/lib` no longer matches `a/lib` and a matched path is always spelled as on disk; only the `package.json` name itself is still found however it is spelled, as it is under npm and Yarn.
  - A symlinked directory matched by a wildcard segment is now entered one level and listed, as one matched by a literal segment already was; `**` still never enters a symlinked directory.

- A brace alternative in a workspace pattern may now contain a `/`, so `packages/{a,b/c}` lists `packages/a` and `packages/b/c`: braces are expanded before the pattern is split into segments, as npm, Yarn, and pnpm do. As a consequence each alternative is read on its own: `{.a,b}` now matches the dot directory `.a`, which the dot rule used to skip, and a `**` alternative such as `{**,a}` now reaches any depth, where it used to match a single directory name. A pattern whose braces expand into more than 100,000 alternatives is an error.

- Add two ways around the workspace detection:

  - `--root <DIR>` names the workspace root directly, so no ancestor of the working directory is looked at: only the `pnpm-workspace.yaml`, `yarn.lock`, or `workspaces` field in that directory decides how its members are enumerated, and a directory with none of them is a single package. A relative `DIR` is taken relative to the working directory; symlinks in `DIR` are resolved, so the root is the physical directory and paths in messages are spelled that way. The option is also read from `CHANGESETTE_ROOT`; it wins over the variable, and an empty value counts as unset.
  - The `changesette.packages` setting of `.changeset/config.json` — `{"changesette": {"packages": ["packages/a", "."]}}` — replaces the member enumeration entirely with the listed directories, each of which must hold a `package.json`. Each entry is a `/`-separated path relative to the root, taken literally: a `*` is a directory named `*`, not a wildcard. `.` and empty segments are dropped and `..` climbs lexically from the root, so an entry may name a directory outside the root, and the package is reported with the resulting relative path: `./packages/a` as `packages/a`, `./` as `.`, `../root/packages/a` as `packages/a`. On Windows, a segment holding a drive prefix, such as `C:` or `C:x`, is an error; elsewhere such a segment is an ordinary directory name. Neither the markers nor the workspace patterns are read, and the root `package.json` is read only when listed, so a pattern the built-in dialect rejects can be worked around by listing the directories. The listed packages still take the usual member qualification and the `ignore` / `privatePackages` settings.

- A workspace pattern may now start with `..` to reach outside the root, as it does under npm, Yarn, and pnpm, including in the `workspaces` field of a Yarn member; a `..` after the first segment remains an error. `get-packages` reports such a member with a `dir` starting with `..`. The `dir` is always the path relative to the root: a member found through the `workspaces` field of a Yarn member is reported from the root rather than from the declaring member, and a pattern that climbs back into the root, such as `../root/packages/*`, lists its members with the direct spelling, `packages/a`. A negation is matched against that same `dir`, so `!packages/b` excludes `packages/b` however it was reached, and `!../ext/o` excludes only a member that stays outside the root.

- Paths in messages are now printed as the operating system spells them: `\` is no longer rewritten to `/` on Windows, and paths are no longer shortened relative to the working directory.

## 6.2.1

### Patch Changes

- Document a workflow recipe adding commit, pull request, and author attributions in the style of `@changesets/changelog-github`.

## 6.2.0

### Minor Changes

- Migrate the interactive prompts of the add command from dialoguer to inquire. Pressing Esc or Ctrl-C during a prompt now cancels the command with exit code 0 instead of killing the process and leaving the cursor hidden.

## 6.1.0

### Minor Changes

- The new `set-summary <id> <summary>` subcommand rewrites the summary of the changeset with the given id, leaving its releases unchanged; the file is rewritten in the canonical form `add` writes, and an empty summary leaves only the frontmatter.

## 6.0.0

### Major Changes

- A `package.json` with an array or object `workspaces` field is now a workspace root on its own: the lockfile requirement is gone, and the Yarn 1 object form is read instead of rejected. During the upward root search, a non-object `package.json` and a directory named `package.json` are now passed over instead of being errors. The `package.json` at a pnpm workspace root is now read even when no pattern matches it, and a parse failure there is an error.

- A `pnpm-workspace.yaml` now marks a pnpm workspace root by its presence alone, a settings-only or empty file included, and it wins over a `workspaces` field in the same directory. The pnpm root package is always a workspace member when its `package.json` qualifies, whether or not a pattern matches it, and no negation excludes it.

- Workspace member candidates are now excluded when their `package.json` lacks a nonempty string `name` or a valid semver `version`, or when their name is shared by another candidate; a non-string name or a duplicated name is no longer an error. The single-package fallback takes the same qualification: a nearest `package.json` failing it now yields a workspace with no members instead of an error. Candidates that are the same physical directory reached under different paths (through a symlink, for example) collapse into a single member instead of counting as a duplicated name. A key holding an invalid value and a duplicated name are reported with a warning on stderr, while a missing `name` or `version` key is reported only at the debug log level. Every member therefore has a unique name and a valid version: `get-packages` always reports `version`, and a changeset naming an excluded package makes `version` fail with a not-found error instead of being silently kept.

- Workspace glob patterns are now matched against manifest file paths with a single built-in dialect: `x/**` includes `x` itself and `!x/**` excludes it, negations are order-independent, every leading `!` toggles the polarity, braces such as `{a,b}` are expanded, explicitly dotted segments such as `.github/*` match, a wildcard-matched symlinked directory is no longer a member (a symlink behind a literal pattern segment still is), and manifests and pnpm-workspace.yaml files starting with a UTF-8 BOM are accepted. Empty patterns (`""`, `"!"`), a `/` inside braces or a character class, and absolute, Windows drive-prefixed (`C:/x`), or `../` patterns are errors instead of being ignored, skipped, or followed.

- A null `packages` in `pnpm-workspace.yaml` and a null `workspaces` in `package.json` are now read as absent, matching npm and pnpm; any other type mismatch — a non-mapping `pnpm-workspace.yaml`, a non-list `packages`, a `workspaces` that is neither an array nor an object carrying a `packages` list, or a non-string pattern entry — is an error, and the `workspaces` type is checked in every `package.json` the upward root search reads.

### Minor Changes

- New info messages report when `init` finds everything already initialized and when `--output` writes the release plan to a file, and `--log-level debug` now reports the discovered workspace members, the reason each package is skipped, candidates excluded by negative patterns or symlinks, and bumps raised by `fixed` / `linked` groups.

- The new `--log-level <LEVEL>` option (`error`, `warn`, `info`, or `debug`; the default is `info`) sets the lowest level of the messages printed to stderr; write the option after the subcommand. Debug messages carry a `debug:` prefix in the style of the existing `warning:` and `error:` ones.

- Filesystem errors swallowed during workspace discovery — an unreadable directory or manifest, a directory entry that cannot be read, or a symlink loop — are now reported as warnings instead of silently dropping the affected candidates, as is a directory entry whose name is not valid UTF-8; discovery still skips over them without aborting, and a plainly missing file or a dangling symlink stays silent.

### Patch Changes

- Error and log messages now render paths with `/` as the separator on Windows instead of `\`.

- The notice that `version` runs in pre mode is now printed at the info level instead of as a warning.

## 5.0.0

### Major Changes

- Private packages and packages without a `version` field are no longer versioned by default; set `privatePackages.version` to `true` in `.changeset/config.json` to keep versioning private packages. The `add` command follows suit: skipped packages are excluded from the interactive prompt, naming one in a bump flag is an error, and `add` (`--empty` included) fails when the workspace has no versionable packages.

- Packages whose `package.json` has no `version` field are now included as workspace members, and `get-packages` reports a `private` field for every package and omits `version` when the `package.json` has none.

- A `package.json` with `workspaces` is now a workspace root only when a `package-lock.json`, `yarn.lock`, `bun.lockb`, or `bun.lock` sits next to it, as changesets requires; without one, discovery keeps climbing and the manifest can only become a single package.

- The `get-packages` command now lists only the packages managed by `version` by default; pass `--all` to list every workspace member.

### Minor Changes

- The `add` command now creates the `.changeset` directory when it is missing, `init` also creates a default `config.json` and backfills missing files, and `version` and `status` treat a missing `.changeset` directory as having no changesets. When `.changeset/config.json` exists, it is now validated as the supported subset of the changesets config format.

- Add the `--open` flag to `add`: after the changeset is created, it opens the file in your editor (`VISUAL`, `EDITOR`, or `vi`) and waits for the editor to exit.

- Add snapshot releases: `version --snapshot [<tag>]` bumps every released package to a throwaway `0.0.0-<suffix>` version, with the suffix rendered from `--snapshot-prerelease-template` or the new `snapshot` config setting (`useCalculatedVersion`, `prereleaseTemplate`) using the `{tag}`, `{timestamp}`, and `{datetime}` placeholders.

- The skip judgment for private, ignored, and versionless packages uses the manifest data gathered during workspace discovery, counting `private` only when it is boolean `true`; `add` and `get-packages` no longer read every member's `package.json`, so a member with an invalid version breaks neither of them, and strict `package.json` validation applies only to the packages being bumped.

- Support the `fixed` and `linked` config settings.

- The release plan JSON written by `version --output` and `status --output` now includes changesets that name only skipped packages, matching the changesets `ReleasePlan`; their files are still left on disk and they produce no releases.

- The `ignore` option in `.changeset/config.json` is now supported with glob patterns including ordered negation, and cannot be combined with the `--ignore` CLI option.

- Add `fixed` and `linked` to the default config written by `init`.

### Patch Changes

- Recognize the title heading of a `CHANGELOG.md` that starts with a UTF-8 BOM, instead of prepending a duplicate title and leaving the BOM in the middle of the file.

- The `init` command now mentions workspaces in the generated `README.md`.

- The JSON output of `get-packages`, and of `version` and `status` with `--output -`, is pretty-printed when stdout is a terminal and single-line otherwise.

- The `--output` help for `version` and `status` no longer claims the JSON is pretty-printed, since it is single-line when stdout is not a terminal.

- Workspace patterns starting with a slash, such as `/packages/*` or `!/packages/a`, are now ignored as in changesets and pnpm instead of being matched as relative paths.

- Fail loudly when bumping a pathologically large version overflows, instead of silently wrapping around in release builds.

- The release plan written to a file by `version` and `status` with `--output` now ends with a newline.

## 4.0.1

### Patch Changes

- Update the setup action references in the README to v4.

## 4.0.0

### Major Changes

- `version` now fails when there are no unreleased changesets, matching `changeset version`; the new `--allow-no-changesets` (`-a`) flag restores the previous success, and exiting pre-release mode is exempt.

- `init`, `add`, `pre`, and `version` now write their status messages to stderr, leaving stdout for machine-readable output.

### Minor Changes

- Add pre-release mode: `pre enter <tag>` and `pre exit` manage `.changeset/pre.json`, and `version` bumps to `-<tag>.<n>` prerelease versions while in pre mode.

- Accept `-` as the `--output` value of `status` and `version` to write the release plan to stdout.

### Patch Changes

- The status command no longer reads CHANGELOG.md files, so an unreadable changelog no longer makes it fail.

- Name new changeset files with three-word petnames instead of ULIDs.

## 3.0.0

### Major Changes

- Add npm and pnpm workspace support.

  - The workspace root is discovered by walking up from the working directory: the first ancestor with a `pnpm-workspace.yaml` declaring a `packages` list or a `package.json` with a `workspaces` array wins, and without one the nearest `package.json` acts as a single-package workspace. `init` creates the `.changeset` directory at the root.
  - Changesets may name multiple packages, and the `none` bump type, empty changesets, and changesets with an empty summary are accepted, as in upstream changesets.
  - Dependencies are never bumped automatically; every bump must be named explicitly in a changeset.
  - Pre-release versions now bump as node-semver's `inc` does: 2.0.0-beta.1 graduates to 2.0.0 instead of being incremented past it.
  - `version --ignore <pkgs>` skips the named packages: changesets naming them are excluded from the release plan and left in place for a later run. Names must match workspace members exactly, and a changeset naming both an ignored and a not-ignored package is an error.
  - Breaking: `add` takes `--major`, `--minor`, and `--patch` package list flags, plus `--empty`, instead of `-b, --bump`.
  - Breaking: `add` no longer prints the bare path of the created changeset. Human-readable command output is informational and may change between releases; scripts should rely on `--output`, `get-packages`, and `get-changelog-entry` instead.
  - Breaking: `version` no longer prints the bare new version; `--output <file>` suppresses stdout and writes the release plan to a file as pretty-printed JSON.
  - Breaking: `version --dry-run` is replaced by a new `status` command: it prints the packages to be bumped, `--verbose` adds the new versions and the changeset files, and `--output <file>` writes the release plan to a file as pretty-printed JSON.
  - Breaking: `changelog` is renamed to `get-changelog-entry <package> <version>`.
  - Breaking: `current` is replaced by `get-packages`, which prints the workspace packages as JSON.
  - Commands no longer panic when a consumer closes stdout early; a broken pipe ends the output quietly.

## 2.0.1

### Patch Changes

- Update the setup action references in the README from @v1 to @v2, and remove the incorrect claim that lockfile handling differs from changesets.

## 2.0.0

### Major Changes

- The version command no longer updates package-lock.json; it now writes only package.json and CHANGELOG.md. If you use npm, run `npm install --package-lock-only` after `changesette version` to sync the lockfile.

## 1.0.1

### Patch Changes

- Add crates.io keywords and categories to the package metadata.

## 1.0.0

### Major Changes

- Declare changesette stable. The CLI contract (commands, flags, stdout/stderr, and exit codes) and the changeset file handling are now covered by semver.

### Minor Changes

- Add `-b` as the short form of `--bump`.

### Patch Changes

- Match the upstream changeset file discovery: symlinked changesets are now read, and a directory with a changeset-like name is now an error.

## 0.1.1

### Patch Changes

- Document all installation methods in the README.

## 0.1.0

### Minor Changes

- Initial release
