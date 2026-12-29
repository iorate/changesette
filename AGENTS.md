# AGENTS.md

This file provides guidance to AI coding agents when working with code in this repository.

## Project Overview

`changesette` is a version and changelog manager for single packages and npm / yarn / pnpm workspaces, using the same changeset file format as [changesets](https://github.com/changesets/changesets).

## Coding Style

- Visibility is set only by the module declarations in `src/lib.rs`: a module that `src/main.rs` or `tests/` uses is `pub mod`, and any other is `mod`. Inside a module, do not use `pub(crate)`: whatever the module shows to the outside is `pub`.
- Do not write doc comments (`///`), except those that become clap's help text.

## Tests

Logic lives in the library and is tested through the public API in `tests/`. `tests/cli.rs` spawns the binary and covers only exit codes, output formats, and one representative case per command. `#[cfg(test)]` tests of private functions are only for intricate pure logic.

## Changesets

When a change affects the published binary or the setup action, add a changeset with `cargo run -- add --<bump> changesette -m <message>`. Write the message as full sentences ending with a period; it becomes a changelog entry as is.

## Verifying Changes

After editing, run `cargo fmt`, `cargo clippy --all-targets -- -D warnings`, and `cargo test`.
